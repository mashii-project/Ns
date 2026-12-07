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
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public class BloodlineShop extends MovieClip
   {
      
      public var treeMC:MovieClip;
      
      public var shareBox:MovieClip;
      
      public var getMoreBtn:MovieClip;
      
      public var btnPrevPage:SimpleButton;
      
      public var pageTxt:TextField;
      
      public var btnHelp:SimpleButton;
      
      public var BLReqTxt:TextField;
      
      public var BLDescTxt:TextField;
      
      public var btnEnter:MovieClip;
      
      public var SEHaveTxt:TextField;
      
      public var skill_0:MovieClip;
      
      public var btnNextPage:SimpleButton;
      
      public var goldTxt:TextField;
      
      public var gold_tooltip:MovieClip;
      
      public var lbl_table_bloodline:TextField;
      
      public var treePriceMC:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var btnConvert:MovieClip;
      
      public var token_tooltip:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var noClanMc:MovieClip;
      
      public var btnLearnPad:MovieClip;
      
      public var skill_2:MovieClip;
      
      public var confirmBox:MovieClip;
      
      public var btnDiscover:MovieClip;
      
      public var treeDescMC:MovieClip;
      
      public var skill_3:MovieClip;
      
      public var lbl_table_desc:TextField;
      
      public var lbl_table_youhave:TextField;
      
      public var lbl_title:TextField;
      
      public var btnExit:SimpleButton;
      
      public var resetHolder:MovieClip;
      
      public var btnReset:MovieClip;
      
      public var SEReqTxt:TextField;
      
      public var tokenTxt:TextField;
      
      public var BLHaveTxt:TextField;
      
      public var SEDescTxt:TextField;
      
      public var lbl_table_require:TextField;
      
      public var emblemMC:MovieClip;
      
      public var panelMC:MovieClip;
      
      public var lbl_table_secret:TextField;
      
      private var trackType:String;
      
      private const trackBL:String = "Extreme";
      
      private const trackSE:String = "Secret";
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const TOTAL_ROOT_SKILL_TREE:uint = 4;
      
      private const TOTAL_BLOODLINE_SKILL_TREE:uint = 6;
      
      private const TOTAL_SECRET_SKILL_TREE:uint = 3;
      
      private var curPageBL:uint = 1;
      
      private var totalPageBL:uint;
      
      private var curPageSE:uint = 1;
      
      private var totalPageSE:uint;
      
      private var connectingAmf:Boolean = false;
      
      internal var BloodlineData_Arr:Array = [];
      
      internal var BloodlineSkill_Arr:Array = [];
      
      internal var char_Arr:Array = [];
      
      internal var charBL_Arr:Array = [];
      
      internal var i:*;
      
      internal var a:uint;
      
      private var selectObj:Object = {};
      
      internal var selectID:uint = 0;
      
      internal var selectSkillID:uint = 0;
      
      internal var selectGold:uint;
      
      internal var selectToken:uint;
      
      internal var blArr:Array = [];
      
      internal var seArr:Array = [];
      
      internal var selectedArr:Array = [];
      
      internal var fix_Arr:Array = [];
      
      private var reward:Object;
      
      private var skillType:String;
      
      private var bloodlineID:String;
      
      public function BloodlineShop()
      {
         addFrameScript(0,this.frame1,60,this.frame61,64,this.frame65);
         super();
      }
      
      public function show() : void
      {
         this.gotoAndPlay("desc");
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
      }
      
      private function eventBtnEnter(param1:MouseEvent) : void
      {
         this.gotoAndPlay("show");
      }
      
      public function gotoBLProfile(param1:MouseEvent = null) : void
      {
         Central.panel.getInstance().hide(this);
         Central.panel.getInstance().show("bloodline_profile");
      }
      
      private function showUpgradePage(param1:MouseEvent) : void
      {
         Central.main.showUpgradeAccount(Central.main.langLib.get(1448),"Talent");
      }
      
      public function showLocalConfirmation(param1:String) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
         this.stop();
         this["confirmBox"]["displayTxt"].text = param1;
         this["confirmBox"]["okBtn"].visible = false;
         this["confirmBox"]["yesBtn"].visible = true;
         this["confirmBox"]["yesBtn"].addEventListener(MouseEvent.CLICK,this.ConfirmDiscover);
         this["confirmBox"]["noBtn"].visible = true;
         this["confirmBox"]["noBtn"].addEventListener(MouseEvent.CLICK,this.onConfrimIdle);
      }
      
      public function showLocalOk(param1:String) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.SHOW);
         this.stop();
         this["confirmBox"]["displayTxt"].text = param1;
         this["confirmBox"]["yesBtn"].visible = false;
         this["confirmBox"]["noBtn"].visible = false;
         this["confirmBox"]["okBtn"].visible = true;
         this["confirmBox"]["okBtn"].addEventListener(MouseEvent.CLICK,this.onConfrimIdle);
      }
      
      public function onConfrimIdle(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
      }
      
      private function eventBtnBL(param1:MouseEvent = null) : void
      {
         this.stop();
         this["panelMC"].gotoAndStop("BL");
         this["treeMC"].gotoAndStop("bloodline1");
         this["treeDescMC"].gotoAndStop("BL");
         this["treePriceMC"].gotoAndStop("BL");
         this["panelMC"]["lbl_bloodline"].text = Central.main.langLib.btnTxt(ButtonData.EXTREME);
         Central.main.initButton(this["panelMC"]["btnSecret"],this.eventBtnSE,ButtonData.SECRET);
         this.clearBLList();
         this.updateBLList();
      }
      
      private function eventBtnSE(param1:MouseEvent) : void
      {
         this.stop();
         this["panelMC"].gotoAndStop("SE");
         this["treeMC"].gotoAndStop("secret1");
         this["treeDescMC"].gotoAndStop("SE");
         this["treePriceMC"].gotoAndStop("SE");
         this["panelMC"]["lbl_secret"].text = Central.main.langLib.btnTxt(ButtonData.SECRET);
         Central.main.initButton(this["panelMC"]["btnBloodline"],this.eventBtnBL,ButtonData.EXTREME);
         this.curPageSE = 1;
         this.clearSEList();
         this.updateSEList();
      }
      
      private function updateGoldDisplay() : void
      {
         Central.main.initButton(this["btnConvert"],this.showConvertGold);
         Central.main.initButton(this["getMoreBtn"],this.showPaymentGateway);
         this["goldTxt"].text = "";
         this["goldTxt"].text = String(Central.main.getMainChar().getGold());
         this["tokenTxt"].text = "";
         this["tokenTxt"].text = String(Account.getAccountBalance());
      }
      
      private function showConvertGold(param1:MouseEvent) : *
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function showPaymentGateway(param1:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function hasBloodline() : Boolean
      {
         var _loc1_:uint = 0;
         var _loc2_:Boolean = false;
         _loc1_ = 0;
         while(_loc1_ < this.char_Arr.length)
         {
            if(this.char_Arr[_loc1_].bloodline_id)
            {
               if(Central.main.BLOODLINE_DATA["bloodline" + this.char_Arr[_loc1_].bloodline_id].type == BloodlineData.SKILL_TYPE_BLOODLINE)
               {
                  _loc2_ = true;
                  break;
               }
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      private function hasSecret() : Object
      {
         var _loc1_:uint = 0;
         var _loc2_:Object = {};
         var _loc3_:int = 0;
         var _loc4_:Array = [];
         var _loc5_:String = "";
         _loc1_ = 0;
         while(_loc1_ < this.char_Arr.length)
         {
            if(this.char_Arr[_loc1_].bloodline_id)
            {
               if(Central.main.BLOODLINE_DATA["bloodline" + this.char_Arr[_loc1_].bloodline_id].type == BloodlineData.SKILL_TYPE_SECRET)
               {
                  _loc4_.push(this.char_Arr[_loc1_].bloodline_id);
               }
            }
            _loc1_++;
         }
         if(_loc4_[0])
         {
            _loc3_ = 1;
            _loc5_ = _loc4_[0];
            _loc2_.numLearn = int(1);
            _loc2_.secretId_1 = String(_loc4_[0]);
            _loc2_.secretId_2 = String("na");
            _loc1_ = 0;
            while(_loc1_ < _loc4_.length)
            {
               if(_loc5_ != _loc4_[_loc1_])
               {
                  _loc3_++;
                  _loc2_.numLearn = int(2);
                  _loc2_.secretId_2 = String(_loc4_[_loc1_]);
                  break;
               }
               _loc1_++;
            }
         }
         else
         {
            _loc2_.numLearn = int(0);
            _loc2_.secretId_1 = String("na");
            _loc2_.secretId_2 = String("na");
         }
         return _loc2_;
      }
      
      private function eventBtnDiscover(param1:MouseEvent) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:uint = 0;
         var _loc6_:Boolean = false;
         var _loc7_:int = 0;
         var _loc8_:Array = [];
         var _loc9_:String = "";
         if(Central.main.getMainChar().getData(DBCharacterData.RANK) < 4)
         {
            this.showLocalOk(String(Central.main.langLib.get(786)));
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this.char_Arr.length)
         {
            if(this.char_Arr[_loc2_].bloodline_id)
            {
               if(Central.main.BLOODLINE_DATA["bloodline" + this.char_Arr[_loc2_].bloodline_id].type == BloodlineData.SKILL_TYPE_BLOODLINE)
               {
                  _loc6_ = true;
                  break;
               }
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < this.char_Arr.length)
         {
            if(this.char_Arr[_loc2_].bloodline_id)
            {
               if(Central.main.BLOODLINE_DATA["bloodline" + this.char_Arr[_loc2_].bloodline_id].type == BloodlineData.SKILL_TYPE_SECRET)
               {
                  _loc8_.push(this.char_Arr[_loc2_].bloodline_id);
                  _loc7_++;
               }
            }
            _loc2_++;
         }
         if(_loc8_[0])
         {
            _loc7_ = 1;
            _loc9_ = _loc8_[0];
            _loc2_ = 0;
            while(_loc2_ < _loc8_.length)
            {
               if(_loc9_ != _loc8_[_loc2_])
               {
                  _loc7_++;
                  _loc9_ = _loc8_[_loc2_];
               }
               _loc2_++;
            }
         }
         if(Account.getAccountType() == Account.FREE)
         {
            if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].premium)
            {
               Central.main.showUpgradeAccount(Central.main.langLib.get(1448),"Talent");
               return;
            }
         }
         if(_loc6_ && Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_BLOODLINE)
         {
            this.showLocalOk(String(Central.main.langLib.get(768)));
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this.char_Arr.length)
         {
            if(this.char_Arr[_loc2_].bloodline_id == this.selectObj.id)
            {
               _loc3_ = Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name;
               this.showLocalOk(String(Central.main.langLib.get(655)).replace("[valmsg]",_loc3_));
               return;
            }
            _loc2_++;
         }
         if(!_loc6_ && Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_BLOODLINE && Central.main.getMainChar().getLevel() < 40)
         {
            this.showLocalOk(String(Central.main.langLib.get(652)).replace("[vallv]",String("40")).replace("[valname]",Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name));
            return;
         }
         if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_SECRET && _loc7_ == 0 && Central.main.getMainChar().getLevel() < 50)
         {
            this.showLocalOk(String(Central.main.langLib.get(652)).replace("[vallv]",String("50")).replace("[valname]",Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name));
            return;
         }
         if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_SECRET && _loc7_ == 1 && Central.main.getMainChar().getLevel() < 60)
         {
            this.showLocalOk(String(Central.main.langLib.get(652)).replace("[vallv]",String("60")).replace("[valname]",Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name));
            return;
         }
         if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_SECRET && _loc7_ == 2)
         {
            this.showLocalOk(String(Central.main.langLib.get(770)));
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this.BloodlineData_Arr.length)
         {
            _loc4_ = this.BloodlineData_Arr[_loc2_].id;
            _loc5_ = uint(_loc4_.slice(9));
            if(this.selectObj.id == _loc5_)
            {
               if(Central.main.getMainChar().getGold() < this.BloodlineData_Arr[_loc2_].gold)
               {
                  this.showLocalOk(Central.main.langLib.get(52));
                  return;
               }
               if(Account.getAccountBalance < this.BloodlineData_Arr[_loc2_].token)
               {
                  this.showLocalOk(Central.main.langLib.get(166));
                  return;
               }
            }
            _loc2_++;
         }
         var _loc10_:String = "";
         if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_BLOODLINE)
         {
            if(this.selectObj.token > 0)
            {
               _loc10_ = String(Central.main.langLib.get(654)).replace("[valPrice]",String(this.selectObj.token + " " + Central.main.langLib.titleTxt(TitleData.TOKEN))).replace("[valname]",String(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name)).replace("[valType]",Central.main.langLib.get(774));
            }
            else if(this.selectObj.gold > 0)
            {
               _loc10_ = String(Central.main.langLib.get(654)).replace("[valPrice]",String(this.selectObj.gold + " " + Central.main.langLib.titleTxt(TitleData.GOLD))).replace("[valname]",String(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name)).replace("[valType]",Central.main.langLib.get(774));
            }
         }
         else if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_SECRET)
         {
            if(this.selectObj.token > 0)
            {
               _loc10_ = String(Central.main.langLib.get(654)).replace("[valPrice]",String(this.selectObj.token + " " + Central.main.langLib.titleTxt(TitleData.TOKEN))).replace("[valname]",String(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name)).replace("[valType]",Central.main.langLib.get(775));
            }
            else if(this.selectObj.gold > 0)
            {
               _loc10_ = String(Central.main.langLib.get(654)).replace("[valPrice]",String(this.selectObj.gold + " " + Central.main.langLib.titleTxt(TitleData.GOLD))).replace("[valname]",String(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].name)).replace("[valType]",Central.main.langLib.get(775));
            }
         }
         this.showLocalConfirmation(_loc10_);
      }
      
      private function ConfirmDiscover(param1:MouseEvent) : void
      {
         this["confirmBox"].gotoAndStop(Timeline.IDLE);
         if(this.connectingAmf)
         {
            return;
         }
         this.connectingAmf = true;
         Central.main.showAmfLoading();
         var _loc2_:String = Central.main.account.getAccountSessionKey();
         var _loc3_:String = String(this.selectObj.id);
         var _loc4_:String = Central.main.updateSequence();
         var _loc5_:String = _loc2_ + _loc3_;
         var _loc6_:String = Central.main.getHash(_loc5_);
         this.bloodlineID = _loc3_;
         Central.main.amfClient.service("BloodlineService.discoverBloodline",[_loc2_,_loc3_,_loc4_,_loc6_],this.BloodlineDiscoverResponse);
      }
      
      private function BloodlineDiscoverResponse(param1:Object) : void
      {
         var response:Object = param1;
         var tmp_char_Arr:Array = null;
         var value3:Object = null;
         var tmp_bloodline_obj:Object = null;
         var session_key:String = null;
         var hash:String = null;
         var seqHash:String = null;
         if(Central.main.validateAmfResponse(response))
         {
            tmp_char_Arr = [];
            for each(value3 in Central.main.getMainChar().bloodline)
            {
               tmp_char_Arr.push(value3);
            }
            tmp_bloodline_obj = {};
            tmp_bloodline_obj.bloodline_id = this.selectObj.id;
            tmp_bloodline_obj.skill_id = "";
            tmp_bloodline_obj.level = "";
            tmp_char_Arr.push(tmp_bloodline_obj);
            this.char_Arr.push(tmp_bloodline_obj);
            Central.main.getMainChar().bloodline = tmp_char_Arr;
            if(this.selectObj.token > 0)
            {
               Account.balance = Account.getAccountBalance() - int(this.selectObj.token);
               try
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE,this.selectObj.id,Central.main.tracking.SALE_TALENT,"",this.selectObj.token);
                  if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + Central.main.tracking.TRACK_SALE,this.selectObj.id,Central.main.tracking.TRACK_PREMIUM,"",this.selectObj.token);
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + Central.main.tracking.TRACK_SALE,this.selectObj.id,Central.main.tracking.TRACK_FREE,"",this.selectObj.token);
                  }
               }
               catch(err:Error)
               {
                  Out.error(this,"TRACK_SALE :: " + err.message);
               }
            }
            else if(this.selectObj.gold > 0)
            {
               Central.main.getMainChar().updateData(DBCharacterData.GOLD,Central.main.getMainChar().getGold() - int(this.selectObj.gold));
               try
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.TRACK_SALE_GOLD,this.selectObj.id,Central.main.tracking.SALE_TALENT,"",this.selectObj.gold);
                  if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + Central.main.tracking.TRACK_SALE,this.selectObj.id,Central.main.tracking.TRACK_PREMIUM,"",this.selectObj.gold);
                  }
                  else
                  {
                     Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + Central.main.tracking.TRACK_SALE,this.selectObj.id,Central.main.tracking.TRACK_FREE,"",this.selectObj.gold);
                  }
               }
               catch(err:Error)
               {
                  Out.error(this,"TRACK_SALE :: " + err.message);
               }
            }
            this.updateGoldDisplay();
            Central.main.getMainChar().saveTP(int(20));
            if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_BLOODLINE)
            {
               this.clearBLList();
               this.updateBLList();
               this.skillType = "5";
               this.trackType = this.trackBL;
            }
            else if(Central.main.BLOODLINE_DATA["bloodline" + this.selectObj.id].type == BloodlineData.SKILL_TYPE_SECRET)
            {
               this.clearSEList();
               this.updateSEList();
               this.skillType = "6";
               this.trackType = this.trackSE;
            }
            try
            {
               if(Central.main.getMainChar().getLevel() >= 1 || Central.main.getMainChar().getLevel() <= 80)
               {
                  Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + Central.main.tracking.TRACK_SALE,Central.main.getMainChar().getLevel(),"Level");
                  Central.main.tracking.generalTrack(Central.main.tracking.SALE_TALENT + "Level",Central.main.getMainChar().getLevel(),this.trackType);
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACK_SALE :: " + err.message);
            }
            this.selectObj = {};
            this.connectingAmf = false;
            Central.main.hideAmfLoading();
            session_key = Central.main.account.getAccountSessionKey();
            hash = session_key + this.skillType;
            seqHash = Central.main.updateSequence();
         }
         else
         {
            Central.main.showInfo("TEST cannot discover");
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
               _loc2_.gotoAndPlay("show");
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
                     if(this.reward.reward_id == "1210")
                     {
                        if(this.skillType == "5")
                        {
                           Out.debug(this,"btn >" + _loc2_["shareBtn"]);
                           Central.main.initButton(_loc2_["shareBtn"],this.onPublishReward,ButtonData.SHARETP);
                           _loc2_["feedTitleTxt"].text = Central.main.langLib.get(788);
                           _loc2_["feedCaptionTxt"].text = String(Central.main.langLib.get(789)).replace("[value]",this.reward.reward_amount.toString()).replace("[talent]",String(Central.main.BLOODLINE_DATA["bloodline" + String(this.bloodlineID)].name));
                        }
                        else if(this.skillType == "6")
                        {
                           Central.main.initButton(_loc2_["shareBtn"],this.onPublishReward,ButtonData.SHARETP);
                           _loc2_["feedTitleTxt"].text = Central.main.langLib.get(790);
                           _loc2_["feedCaptionTxt"].text = String(Central.main.langLib.get(791)).replace("[value]",this.reward.reward_amount.toString()).replace("[talent]",String(Central.main.BLOODLINE_DATA["bloodline" + String(this.bloodlineID)].name));
                        }
                        Central.main.proc.loadIcon("wf_22",_loc4_,"wf_22",null);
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
               this.gotoBLProfile();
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
               Central.sns.publishShareFeed(SNSData.FEED_FR_DISCOVER_BLOODLINE,this.reward.wallfeed_id,String(Central.main.BLOODLINE_DATA["bloodline" + String(this.bloodlineID)].name));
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
         this.gotoBLProfile();
      }
      
      private function changePageBL(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnPrevPage":
               --this.curPageBL;
               if(this.curPageBL < 1)
               {
                  this.curPageBL = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "btnNextPage":
               ++this.curPageBL;
               if(this.curPageBL > this.totalPageBL)
               {
                  this.curPageBL = this.totalPageBL;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.clearBLList();
         this.updateBLList();
      }
      
      private function changePageSE(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "btnPrevPage":
               --this.curPageSE;
               if(this.curPageSE < 1)
               {
                  this.curPageSE = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
               break;
            case "btnNextPage":
               ++this.curPageSE;
               if(this.curPageSE > this.totalPageSE)
               {
                  this.curPageSE = this.totalPageSE;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
         }
         this.clearSEList();
         this.updateSEList();
      }
      
      private function clearBLList() : void
      {
         this.i = 0;
         while(this.i < this.TOTAL_ROOT_SKILL_TREE)
         {
            this["skill_" + this.i].data = "";
            GF.removeAllChild(this["skill_" + this.i]["icon"]["holder"]);
            this["skill_" + this.i]["nameTxt"].text = "";
            this["skill_" + this.i]["emblemMC"].gotoAndStop(Timeline.IDLE);
            this["skill_" + this.i].removeEventListener(MouseEvent.CLICK,this.eventChangeTree);
            MovieClipButton.highlight(this["skill_" + this.i],false);
            this["skill_" + this.i]["iconBlock"].visible = false;
            this["skill_" + this.i].visible = false;
            ++this.i;
         }
         this.i = 0;
         while(this.i < this.TOTAL_BLOODLINE_SKILL_TREE)
         {
            this["treeMC"].gotoAndPlay("bloodline1");
            this["treeMC"]["skill_" + this.i].item = "";
            GF.removeAllChild(this["treeMC"]["skill_" + this.i]["holder"]);
            Central.main.hideDynamicTooltip(this["treeMC"]["skill_" + this.i]);
            ++this.i;
         }
         this["treeDescMC"].gotoAndStop("BL");
         this["treeDescMC"]["treeNameTxt"].text = "";
         this["treeDescMC"]["treeDescTxt"].htmlText = "";
         this["treePriceMC"].gotoAndStop("BL");
         this["treePriceMC"]["treePriceTxt"].text = "";
         this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
         this["treePriceMC"]["priceToken"].text = "";
         this["treePriceMC"]["priceGold"].text = "";
         this["emblemMC"].gotoAndStop(Timeline.IDLE);
         this["btnLearnPad"].visible = false;
         this["btnDiscover"].visible = false;
         this["btnDiscover"].filters = null;
      }
      
      private function updateBLList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Boolean = false;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         _loc4_ = this.hasBloodline();
         this.blArr = [];
         this.selectedArr = [];
         this.i = 0;
         while(this.i < this.BloodlineData_Arr.length)
         {
            if(this.BloodlineData_Arr[this.i].type == BloodlineData.SKILL_TYPE_BLOODLINE)
            {
               Out.debug(this,"blArr :: BloodlineData_Arr[i] >> " + this.BloodlineData_Arr[this.i].bloodline_id);
               this.blArr.push(this.BloodlineData_Arr[this.i]);
            }
            ++this.i;
         }
         this.blArr.sortOn("id",Array.CASEINSENSITIVE);
         _loc7_ = this.blArr.length;
         this.totalPageBL = Math.ceil(_loc7_ / this.TOTAL_ROOT_SKILL_TREE);
         if(this.totalPageBL <= 0)
         {
            this.totalPageBL = 1;
         }
         if(this.totalPageBL < this.curPageBL)
         {
            this.curPageBL = this.totalPageBL;
         }
         _loc1_ = this.curPageBL * this.TOTAL_ROOT_SKILL_TREE;
         if(_loc7_ < _loc1_)
         {
            _loc1_ = _loc7_;
         }
         this.i = (this.curPageBL - 1) * this.TOTAL_ROOT_SKILL_TREE;
         while(this.i < _loc1_)
         {
            this["skill_" + _loc8_].visible = true;
            this["skill_" + _loc8_]["nameTxt"].text = this.blArr[this.i].name;
            _loc2_ = this["skill_" + _loc8_]["icon"]["holder"];
            _loc3_ = Central.main.getLib(this.blArr[this.i].id);
            _loc2_.addChild(_loc3_);
            if(this.blArr[this.i].premium)
            {
               this["skill_" + this.i]["emblemMC"].gotoAndStop(Timeline.SHOW);
               this["skill_" + this.i]["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
            }
            else if(this.i == 4)
            {
               this["skill_0"]["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else if(this.i == 5)
            {
               this["skill_1"]["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else
            {
               this["skill_" + this.i]["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            this["skill_" + _loc8_].data = this.blArr[this.i];
            this["skill_" + _loc8_].addEventListener(MouseEvent.CLICK,this.eventChangeTree);
            if(_loc4_)
            {
               if(this.i == 4)
               {
                  this["skill_0"]["iconBlock"].visible = true;
               }
               else if(this.i == 5)
               {
                  this["skill_1"]["iconBlock"].visible = true;
               }
               else
               {
                  this["skill_" + this.i]["iconBlock"].visible = true;
               }
            }
            this["skill_" + _loc8_].buttonMode = true;
            _loc8_++;
            ++this.i;
         }
         this["treeDescMC"]["treeNameTxt"].text = this["skill_0"].data.name;
         this["treeDescMC"]["treeDescTxt"].htmlText = this["skill_0"].data.description;
         this["skill_0"].buttonMode = false;
         MovieClipButton.highlight(this["skill_0"]);
         this["treeMC"].gotoAndStop(this["skill_0"].data.id);
         var _loc9_:String = String(this["skill_0"].data.id);
         this.selectID = uint(_loc9_.slice(9));
         this.i = 0;
         while(this.i < this.BloodlineSkill_Arr.length)
         {
            if(this.BloodlineSkill_Arr[this.i].bloodline_id == this.selectID)
            {
               this.selectedArr.push(this.BloodlineSkill_Arr[this.i]);
            }
            ++this.i;
         }
         this.selectedArr.sortOn("skill_id",Array.CASEINSENSITIVE);
         var _loc10_:String = "";
         this.i = 0;
         while(this.i < this.selectedArr.length)
         {
            _loc5_ = String(this.selectedArr[this.i].skill_id);
            _loc6_ = "";
            _loc6_ = _loc5_.slice(5);
            this.a = 0;
            while(this.a < this.fix_Arr.length)
            {
               if(_loc6_ == this.fix_Arr[this.a].skill_id)
               {
                  _loc2_ = this["treeMC"]["skill_" + this.fix_Arr[this.a].mc]["holder"];
                  this["treeMC"]["skill_" + this.fix_Arr[this.a].mc].item = this.selectedArr[this.i];
                  this.addDynamicTooltip(this["treeMC"]["skill_" + this.fix_Arr[this.a].mc],this.selectedArr[this.i]);
                  if(this.fix_Arr[this.a].mc == 0)
                  {
                     _loc10_ = this.selectedArr[this.i].swf_name;
                  }
               }
               ++this.a;
            }
            _loc3_ = Central.main.getLib(this.selectedArr[this.i].swf_name);
            _loc2_.addChild(_loc3_);
            ++this.i;
         }
         if(this["skill_0"].data.gold > 0)
         {
            this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
            this["treePriceMC"]["priceToken"].text = "";
            this["treePriceMC"]["priceGold"].text = String(this["skill_0"].data.gold);
         }
         else if(this["skill_0"].data.token > 0)
         {
            this["treePriceMC"]["priceIcon"].gotoAndStop("token");
            this["treePriceMC"]["priceGold"].text = "";
            this["treePriceMC"]["priceToken"].text = String(this["skill_0"].data.token);
         }
         this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(765);
         if(_loc4_)
         {
            this["btnDiscover"].visible = false;
            this["btnLearnPad"].visible = true;
            this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(768));
            if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
            {
               this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
            }
            this["emblemMC"].gotoAndStop(Timeline.IDLE);
         }
         else
         {
            this["btnLearnPad"].visible = false;
            this["btnDiscover"].visible = true;
            if(this["skill_0"].data.premium)
            {
               this["emblemMC"].gotoAndStop(Timeline.SHOW);
               this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
            }
            else
            {
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            if(Central.main.getMainChar().getLevel() >= BloodlineData.BLOODLINE_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
            {
               if(this["skill_0"].data.gold > Central.main.getMainChar().getGold() || this["skill_0"].data.token > Account.getAccountBalance() || Boolean(this["skill_0"].data.premium) && Boolean(Account.getAccountType() == Account.FREE))
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
               else
               {
                  this["btnDiscover"].filters = null;
                  Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
            else
            {
               this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
            }
         }
         this.selectObj = {};
         this.selectObj.id = this.selectID;
         this.selectObj.gold = this["skill_0"].data.gold;
         this.selectObj.token = this["skill_0"].data.token;
         this["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.changePageBL);
         this["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.changePageBL);
         this["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.changePageSE);
         this["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.changePageSE);
         this["pageTxt"].text = this.curPageBL + " / " + this.totalPageBL;
         this["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePageBL);
         this["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePageBL);
         if(this.hasBloodline())
         {
            this["btnReset"].visible = true;
            Central.main.initButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
         }
         else
         {
            this["btnReset"].visible = false;
            Central.main.disableButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
         }
      }
      
      private function clearSEList() : void
      {
         this.i = 0;
         while(this.i < this.TOTAL_ROOT_SKILL_TREE)
         {
            this["skill_" + this.i].data = "";
            GF.removeAllChild(this["skill_" + this.i]["icon"]["holder"]);
            this["skill_" + this.i]["nameTxt"].text = "";
            this["skill_" + this.i]["emblemMC"].gotoAndStop(Timeline.IDLE);
            this["skill_" + this.i].removeEventListener(MouseEvent.CLICK,this.eventChangeTree);
            MovieClipButton.highlight(this["skill_" + this.i],false);
            this["skill_" + this.i]["iconBlock"].visible = false;
            this["skill_" + this.i].visible = false;
            ++this.i;
         }
         this.i = 0;
         while(this.i < this.TOTAL_SECRET_SKILL_TREE)
         {
            this["treeMC"].gotoAndPlay("bloodline1");
            this["treeMC"]["skill_" + this.i].item = "";
            GF.removeAllChild(this["treeMC"]["skill_" + this.i]["holder"]);
            Central.main.hideDynamicTooltip(this["treeMC"]["skill_" + this.i]);
            ++this.i;
         }
         this["treeDescMC"].gotoAndStop("SE");
         this["treeDescMC"]["treeNameTxt"].text = "";
         this["treeDescMC"]["treeDescTxt"].htmlText = "";
         this["treePriceMC"].gotoAndStop("SE");
         this["treePriceMC"]["treePriceTxt"].text = "";
         this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
         this["treePriceMC"]["priceToken"].text = "";
         this["treePriceMC"]["priceGold"].text = "";
         this["emblemMC"].gotoAndStop(Timeline.IDLE);
         this["btnLearnPad"].visible = false;
         this["btnDiscover"].visible = false;
         this["btnDiscover"].filters = null;
      }
      
      private function updateSEList() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:uint = 0;
         var _loc8_:uint = 0;
         _loc4_ = this.hasSecret();
         this.seArr = [];
         this.selectedArr = [];
         this.i = 0;
         while(this.i < this.BloodlineData_Arr.length)
         {
            if(this.BloodlineData_Arr[this.i].type == BloodlineData.SKILL_TYPE_SECRET)
            {
               Out.debug(this,"seArr :: BloodlineData_Arr[i]type >> " + this.BloodlineData_Arr[this.i].type);
               Out.debug(this,"seArr :: BloodlineData_Arr[i]bloodline_id >> " + this.BloodlineData_Arr[this.i].bloodline_id);
               this.seArr.push(this.BloodlineData_Arr[this.i]);
            }
            ++this.i;
         }
         this.seArr.sortOn("id",Array.CASEINSENSITIVE);
         _loc7_ = this.seArr.length;
         this.totalPageSE = Math.ceil(_loc7_ / this.TOTAL_ROOT_SKILL_TREE);
         if(this.totalPageSE <= 0)
         {
            this.totalPageSE = 1;
         }
         if(this.totalPageSE < this.curPageSE)
         {
            this.curPageSE = this.totalPageSE;
         }
         _loc1_ = this.curPageSE * this.TOTAL_ROOT_SKILL_TREE;
         if(_loc7_ < _loc1_)
         {
            _loc1_ = _loc7_;
         }
         this.i = (this.curPageSE - 1) * this.TOTAL_ROOT_SKILL_TREE;
         while(this.i < _loc1_)
         {
            this["skill_" + _loc8_].visible = true;
            this["skill_" + _loc8_]["nameTxt"].text = this.seArr[this.i].name;
            _loc2_ = this["skill_" + _loc8_]["icon"]["holder"];
            _loc3_ = Central.main.getLib(this.seArr[this.i].id);
            _loc2_.addChild(_loc3_);
            if(this.seArr[this.i].premium)
            {
               this["skill_" + _loc8_]["emblemMC"].gotoAndStop(Timeline.SHOW);
               this["skill_" + _loc8_]["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
            }
            else
            {
               this["skill_" + _loc8_]["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            this["skill_" + _loc8_].data = this.seArr[this.i];
            this["skill_" + _loc8_].addEventListener(MouseEvent.CLICK,this.eventChangeTree);
            if(_loc4_.numLearn == 1)
            {
               if(String("bloodline" + _loc4_.secretId_1) == String(this.seArr[this.i].id))
               {
                  this["skill_" + _loc8_]["iconBlock"].visible = true;
               }
            }
            if(_loc4_.numLearn == 2)
            {
               if(String("bloodline" + _loc4_.secretId_1) == String(this.seArr[this.i].id))
               {
                  this["skill_" + _loc8_]["iconBlock"].visible = true;
               }
               if(String("bloodline" + _loc4_.secretId_2) == String(this.seArr[this.i].id))
               {
                  this["skill_" + _loc8_]["iconBlock"].visible = true;
               }
            }
            this["skill_" + _loc8_].buttonMode = true;
            _loc8_++;
            ++this.i;
         }
         this["treeDescMC"]["treeNameTxt"].text = this["skill_0"].data.name;
         this["treeDescMC"]["treeDescTxt"].htmlText = this["skill_0"].data.description;
         this["skill_0"].buttonMode = false;
         MovieClipButton.highlight(this["skill_0"]);
         this["treeMC"].gotoAndStop("secret1");
         var _loc9_:String = String(this["skill_0"].data.id);
         this.selectID = uint(_loc9_.slice(9));
         this.i = 0;
         while(this.i < this.BloodlineSkill_Arr.length)
         {
            if(this.BloodlineSkill_Arr[this.i].bloodline_id == this.selectID)
            {
               this.selectedArr.push(this.BloodlineSkill_Arr[this.i]);
            }
            ++this.i;
         }
         this.selectedArr.sortOn("skill_id",Array.CASEINSENSITIVE);
         var _loc10_:String = "";
         this.i = 0;
         while(this.i < this.selectedArr.length)
         {
            _loc5_ = String(this.selectedArr[this.i].skill_id);
            _loc6_ = "";
            _loc6_ = _loc5_.slice(5);
            this.a = 0;
            while(this.a < this.fix_Arr.length)
            {
               if(_loc6_ == this.fix_Arr[this.a].skill_id)
               {
                  _loc2_ = this["treeMC"]["skill_" + this.fix_Arr[this.a].mc]["holder"];
                  this["treeMC"]["skill_" + this.fix_Arr[this.a].mc].item = this.selectedArr[this.i];
                  this.addDynamicTooltip(this["treeMC"]["skill_" + this.fix_Arr[this.a].mc],this.selectedArr[this.i]);
                  if(this.fix_Arr[this.a].mc == 0)
                  {
                     _loc10_ = this.selectedArr[this.i].swf_name;
                  }
               }
               ++this.a;
            }
            _loc3_ = Central.main.getLib(this.selectedArr[this.i].swf_name);
            _loc2_.addChild(_loc3_);
            ++this.i;
         }
         if(this["skill_0"].data.gold > 0)
         {
            this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
            this["treePriceMC"]["priceToken"].text = "";
            this["treePriceMC"]["priceGold"].text = String(this["skill_0"].data.gold);
         }
         else if(this["skill_0"].data.token > 0)
         {
            this["treePriceMC"]["priceIcon"].gotoAndStop("token");
            this["treePriceMC"]["priceGold"].text = "";
            this["treePriceMC"]["priceToken"].text = String(this["skill_0"].data.token);
         }
         if(_loc4_.numLearn == 1)
         {
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
            this["btnDiscover"].visible = false;
            this["btnLearnPad"].visible = true;
            this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(769));
            if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
            {
               this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
            }
            this["emblemMC"].gotoAndStop(Timeline.IDLE);
         }
         else
         {
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(766);
            this["btnLearnPad"].visible = false;
            this["btnDiscover"].visible = true;
            if(this["skill_0"].data.premium)
            {
               this["emblemMC"].gotoAndStop(Timeline.SHOW);
               this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
            }
            else
            {
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
            {
               if(this["skill_0"].data.gold > Central.main.getMainChar().getGold() || this["skill_0"].data.token > Account.getAccountBalance() || Boolean(this["skill_0"].data.premium) && Boolean(Account.getAccountType() == Account.FREE))
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
               else
               {
                  this["btnDiscover"].filters = null;
                  Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
            else
            {
               this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
            }
         }
         if(_loc4_.numLearn == 1)
         {
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
            if(this["skill_0"].data.id == String("bloodline" + _loc4_.secretId_1))
            {
               this["btnDiscover"].visible = false;
               this["btnLearnPad"].visible = true;
               this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(769));
               if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
               {
                  this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
               }
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else
            {
               this["btnLearnPad"].visible = false;
               this["btnDiscover"].visible = true;
               if(this["skill_0"].data.premium)
               {
                  this["emblemMC"].gotoAndStop(Timeline.SHOW);
                  this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
               }
               else
               {
                  this["emblemMC"].gotoAndStop(Timeline.IDLE);
               }
               if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET2_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6)
               {
                  if(this["skill_0"].data.gold > Central.main.getMainChar().getGold() || this["skill_0"].data.token > Account.getAccountBalance() || Boolean(this["skill_0"].data.premium) && Boolean(Account.getAccountType() == Account.FREE))
                  {
                     this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
                  else
                  {
                     this["btnDiscover"].filters = null;
                     Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
               }
               else
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
         }
         else if(_loc4_.numLearn == 2)
         {
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
            this["btnDiscover"].visible = false;
            this["btnLearnPad"].visible = true;
            this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(770));
            if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
            {
               this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
            }
            this["emblemMC"].gotoAndStop(Timeline.IDLE);
         }
         else
         {
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(766);
            this["btnLearnPad"].visible = false;
            this["btnDiscover"].visible = true;
            if(this["skill_0"].data.premium)
            {
               this["emblemMC"].gotoAndStop(Timeline.SHOW);
               this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
            }
            else
            {
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
            {
               if(this["skill_0"].data.gold > Central.main.getMainChar().getGold() || this["skill_0"].data.token > Account.getAccountBalance() || Boolean(this["skill_0"].data.premium) && Boolean(Account.getAccountType() == Account.FREE))
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
               else
               {
                  this["btnDiscover"].filters = null;
                  Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
            else
            {
               this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
            }
         }
         this.selectObj = {};
         this.selectObj.id = this.selectID;
         this.selectObj.gold = this["skill_0"].data.gold;
         this.selectObj.token = this["skill_0"].data.token;
         this["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.changePageBL);
         this["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.changePageBL);
         this["btnPrevPage"].removeEventListener(MouseEvent.CLICK,this.changePageSE);
         this["btnNextPage"].removeEventListener(MouseEvent.CLICK,this.changePageSE);
         this["pageTxt"].text = this.curPageSE + " / " + this.totalPageSE;
         this["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePageSE);
         this["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePageSE);
         if(_loc4_.numLearn > 0)
         {
            this["btnReset"].visible = true;
            Central.main.initButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
         }
         else
         {
            this["btnReset"].visible = false;
            Central.main.disableButton(this["btnReset"],this.resetBloodline,ButtonData.RESET_JUTSU);
         }
      }
      
      private function eventChangeTree(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:* = undefined;
         var _loc5_:Boolean = false;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:String = null;
         this.i = 0;
         while(this.i < this.TOTAL_ROOT_SKILL_TREE)
         {
            this["skill_" + this.i].buttonMode = true;
            MovieClipButton.highlight(this["skill_" + this.i],false);
            ++this.i;
         }
         this.selectObj = {};
         this.selectedArr = [];
         var _loc9_:MovieClip = MovieClip(param1.currentTarget);
         var _loc10_:String = "";
         var _loc11_:String = "";
         _loc5_ = this.hasBloodline();
         _loc6_ = this.hasSecret();
         _loc9_.buttonMode = false;
         MovieClipButton.highlight(_loc9_);
         this.selectObj.gold = _loc9_.data.gold;
         this.selectObj.token = _loc9_.data.token;
         if(_loc9_.data.type == BloodlineData.SKILL_TYPE_BLOODLINE)
         {
            this.i = 0;
            while(this.i < this.TOTAL_BLOODLINE_SKILL_TREE)
            {
               this["treeMC"].gotoAndPlay("bloodline1");
               this["treeMC"]["skill_" + this.i].item = "";
               GF.removeAllChild(this["treeMC"]["skill_" + this.i]["holder"]);
               Central.main.hideDynamicTooltip(this["treeMC"]["skill_" + this.i]);
               ++this.i;
            }
            this["treeDescMC"].gotoAndStop("BL");
            this["treeDescMC"]["treeNameTxt"].text = "";
            this["treeDescMC"]["treeDescTxt"].htmlText = "";
            this["treePriceMC"].gotoAndStop("BL");
            this["treePriceMC"]["treePriceTxt"].text = "";
            this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
            this["treePriceMC"]["priceToken"].text = "";
            this["treePriceMC"]["priceGold"].text = "";
            this["treeDescMC"]["treeNameTxt"].text = _loc9_.data.name;
            this["treeDescMC"]["treeDescTxt"].htmlText = _loc9_.data.description;
            if(_loc9_.data.id == "bloodline10" || _loc9_.data.id == "bloodline11")
            {
               this["treeMC"].gotoAndStop("bloodline1");
            }
            else
            {
               this["treeMC"].gotoAndStop(_loc9_.data.id);
            }
            _loc7_ = String(_loc9_.data.id);
            this.selectID = uint(_loc7_.slice(9));
            this.selectObj.id = this.selectID;
            this.i = 0;
            while(this.i < this.BloodlineSkill_Arr.length)
            {
               if(this.BloodlineSkill_Arr[this.i].bloodline_id == this.selectID)
               {
                  this.selectedArr.push(this.BloodlineSkill_Arr[this.i]);
               }
               ++this.i;
            }
            this.selectedArr.sortOn("skill_id",Array.CASEINSENSITIVE);
            _loc10_ = "";
            this.i = 0;
            while(this.i < this.selectedArr.length)
            {
               _loc4_ = String(this.selectedArr[this.i].skill_id);
               _loc11_ = _loc4_.slice(5);
               this.a = 0;
               while(this.a < this.fix_Arr.length)
               {
                  if(_loc11_ == this.fix_Arr[this.a].skill_id)
                  {
                     _loc2_ = this["treeMC"]["skill_" + this.fix_Arr[this.a].mc]["holder"];
                     this["treeMC"]["skill_" + this.fix_Arr[this.a].mc].item = this.selectedArr[this.i];
                     this.addDynamicTooltip(this["treeMC"]["skill_" + this.fix_Arr[this.a].mc],this.selectedArr[this.i]);
                     if(this.fix_Arr[this.a].mc == 0)
                     {
                        _loc10_ = this.selectedArr[this.i].swf_name;
                     }
                  }
                  ++this.a;
               }
               _loc3_ = Central.main.getLib(this.selectedArr[this.i].swf_name);
               _loc2_.addChild(_loc3_);
               ++this.i;
            }
            if(_loc9_.data.gold > 0)
            {
               this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
               this["treePriceMC"]["priceToken"].text = "";
               this["treePriceMC"]["priceGold"].text = String(_loc9_.data.gold);
            }
            else if(_loc9_.data.token > 0)
            {
               this["treePriceMC"]["priceIcon"].gotoAndStop("token");
               this["treePriceMC"]["priceGold"].text = "";
               this["treePriceMC"]["priceToken"].text = String(_loc9_.data.token);
            }
            this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(765);
            if(_loc5_)
            {
               this["btnDiscover"].visible = false;
               this["btnLearnPad"].visible = true;
               this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(768));
               if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
               {
                  this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
               }
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else
            {
               this["btnLearnPad"].visible = false;
               this["btnDiscover"].visible = true;
               if(_loc9_.data.premium)
               {
                  this["emblemMC"].gotoAndStop(Timeline.SHOW);
                  this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
               }
               else
               {
                  this["emblemMC"].gotoAndStop(Timeline.IDLE);
               }
               if(Central.main.getMainChar().getLevel() >= BloodlineData.BLOODLINE_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
               {
                  if(_loc9_.data.gold > Central.main.getMainChar().getGold() || _loc9_.data.token > Account.getAccountBalance() || Boolean(_loc9_.data.premium) && Boolean(Account.getAccountType() == Account.FREE))
                  {
                     this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
                  else
                  {
                     this["btnDiscover"].filters = null;
                     Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
               }
               else
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
         }
         else if(_loc9_.data.type == BloodlineData.SKILL_TYPE_SECRET)
         {
            this.i = 0;
            while(this.i < this.TOTAL_SECRET_SKILL_TREE)
            {
               this["treeMC"].gotoAndPlay("bloodline1");
               this["treeMC"]["skill_" + this.i].item = "";
               GF.removeAllChild(this["treeMC"]["skill_" + this.i]["holder"]);
               Central.main.hideDynamicTooltip(this["treeMC"]["skill_" + this.i]);
               ++this.i;
            }
            this["treeDescMC"].gotoAndStop("SE");
            this["treeDescMC"]["treeNameTxt"].text = "";
            this["treeDescMC"]["treeDescTxt"].htmlText = "";
            this["treePriceMC"].gotoAndStop("SE");
            this["treePriceMC"]["treePriceTxt"].text = "";
            this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
            this["treePriceMC"]["priceToken"].text = "";
            this["treePriceMC"]["priceGold"].text = "";
            this["treeDescMC"]["treeNameTxt"].text = _loc9_.data.name;
            this["treeDescMC"]["treeDescTxt"].htmlText = _loc9_.data.description;
            this["treeMC"].gotoAndStop("secret1");
            _loc8_ = String(_loc9_.data.id);
            this.selectID = uint(_loc8_.slice(9));
            this.selectObj.id = this.selectID;
            this.i = 0;
            while(this.i < this.BloodlineSkill_Arr.length)
            {
               if(this.BloodlineSkill_Arr[this.i].bloodline_id == this.selectID)
               {
                  this.selectedArr.push(this.BloodlineSkill_Arr[this.i]);
               }
               ++this.i;
            }
            this.selectedArr.sortOn("skill_id",Array.CASEINSENSITIVE);
            _loc10_ = "";
            this.i = 0;
            while(this.i < this.selectedArr.length)
            {
               _loc4_ = String(this.selectedArr[this.i].skill_id);
               _loc11_ = _loc4_.slice(5);
               this.a = 0;
               while(this.a < this.fix_Arr.length)
               {
                  if(_loc11_ == this.fix_Arr[this.a].skill_id)
                  {
                     _loc2_ = this["treeMC"]["skill_" + this.fix_Arr[this.a].mc]["holder"];
                     this["treeMC"]["skill_" + this.fix_Arr[this.a].mc].item = this.selectedArr[this.i];
                     this.addDynamicTooltip(this["treeMC"]["skill_" + this.fix_Arr[this.a].mc],this.selectedArr[this.i]);
                     if(this.fix_Arr[this.a].mc == 0)
                     {
                        _loc10_ = this.selectedArr[this.i].swf_name;
                     }
                  }
                  ++this.a;
               }
               _loc3_ = Central.main.getLib(this.selectedArr[this.i].swf_name);
               _loc2_.addChild(_loc3_);
               ++this.i;
            }
            if(_loc9_.data.gold > 0)
            {
               this["treePriceMC"]["priceIcon"].gotoAndStop("gold");
               this["treePriceMC"]["priceToken"].text = "";
               this["treePriceMC"]["priceGold"].text = String(_loc9_.data.gold);
            }
            else if(_loc9_.data.token > 0)
            {
               this["treePriceMC"]["priceIcon"].gotoAndStop("token");
               this["treePriceMC"]["priceGold"].text = "";
               this["treePriceMC"]["priceToken"].text = String(_loc9_.data.token);
            }
            if(_loc6_.numLearn == 1)
            {
               this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
               this["btnDiscover"].visible = false;
               this["btnLearnPad"].visible = true;
               this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(769));
               if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
               {
                  this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
               }
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else
            {
               this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(766);
               this["btnLearnPad"].visible = false;
               this["btnDiscover"].visible = true;
               if(_loc9_.data.premium)
               {
                  this["emblemMC"].gotoAndStop(Timeline.SHOW);
                  this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
               }
               else
               {
                  this["emblemMC"].gotoAndStop(Timeline.IDLE);
               }
               if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
               {
                  if(_loc9_.data.gold > Central.main.getMainChar().getGold() || _loc9_.data.token > Account.getAccountBalance() || Boolean(_loc9_.data.premium) && Boolean(Account.getAccountType() == Account.FREE))
                  {
                     this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
                  else
                  {
                     this["btnDiscover"].filters = null;
                     Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
               }
               else
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
            if(_loc6_.numLearn == 1)
            {
               this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
               if(_loc9_.data.id == String("bloodline" + _loc6_.secretId_1))
               {
                  this["btnDiscover"].visible = false;
                  this["btnLearnPad"].visible = true;
                  this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(769));
                  if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
                  {
                     this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
                  }
                  this["emblemMC"].gotoAndStop(Timeline.IDLE);
               }
               else
               {
                  this["btnLearnPad"].visible = false;
                  this["btnDiscover"].visible = true;
                  if(_loc9_.data.premium)
                  {
                     this["emblemMC"].gotoAndStop(Timeline.SHOW);
                     this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
                  }
                  else
                  {
                     this["emblemMC"].gotoAndStop(Timeline.IDLE);
                  }
                  if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET2_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 6)
                  {
                     if(_loc9_.data.gold > Central.main.getMainChar().getGold() || _loc9_.data.token > Account.getAccountBalance() || Boolean(_loc9_.data.premium) && Boolean(Account.getAccountType() == Account.FREE))
                     {
                        this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                     }
                     else
                     {
                        this["btnDiscover"].filters = null;
                        Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                     }
                  }
                  else
                  {
                     this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
               }
            }
            else if(_loc6_.numLearn == 2)
            {
               this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(767);
               this["btnDiscover"].visible = false;
               this["btnLearnPad"].visible = true;
               this["btnLearnPad"]["txt"].text = String(Central.main.langLib.get(770));
               if(this["btnDiscover"].hasEventListener(MouseEvent.CLICK))
               {
                  this["btnDiscover"].removeEventListener(MouseEvent.CLICK,this.eventBtnDiscover);
               }
               this["emblemMC"].gotoAndStop(Timeline.IDLE);
            }
            else
            {
               this["treePriceMC"]["treePriceTxt"].text = Central.main.langLib.get(766);
               this["btnLearnPad"].visible = false;
               this["btnDiscover"].visible = true;
               if(_loc9_.data.premium)
               {
                  this["emblemMC"].gotoAndStop(Timeline.SHOW);
                  this["emblemMC"]["btn"].addEventListener(MouseEvent.CLICK,this.showUpgradePage);
               }
               else
               {
                  this["emblemMC"].gotoAndStop(Timeline.IDLE);
               }
               if(Central.main.getMainChar().getLevel() >= BloodlineData.SECRET1_LEVEL && Central.main.getMainChar().getData(DBCharacterData.RANK) >= 4)
               {
                  if(_loc9_.data.gold > Central.main.getMainChar().getGold() || _loc9_.data.token > Account.getAccountBalance() || Boolean(_loc9_.data.premium) && Boolean(Account.getAccountType() == Account.FREE))
                  {
                     this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
                  else
                  {
                     this["btnDiscover"].filters = null;
                     Central.main.initButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
                  }
               }
               else
               {
                  this.disableButton(this["btnDiscover"],this.eventBtnDiscover,ButtonData.DISCOVER);
               }
            }
         }
      }
      
      private function onShow() : void
      {
         this.stop();
         this["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         this.updateGoldDisplay();
         var _loc1_:MovieClip = this["panelMC"];
         _loc1_["lbl_bloodline"].text = Central.main.langLib.btnTxt(ButtonData.EXTREME);
         Central.main.initButton(_loc1_["btnSecret"],this.eventBtnSE,ButtonData.SECRET);
         this.clearBLList();
         this.updateBLList();
      }
      
      private function resetBloodline(param1:MouseEvent) : void
      {
         Out.debug(this,"resetBloodline :: reset Bloodline");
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
         Out.debug(this,"popupProgress :: reset Bloodline");
         _loc1_ = Item.getItem("popup_reset_skill");
         var _loc2_:MovieClip = _loc1_.getAsset("ninjasaga.linkage.ResetTalent_Skill");
         GF.removeAllChild(this["resetHolder"]);
         this["resetHolder"].addChild(_loc2_);
         _loc2_.show("BloodlineShop");
      }
      
      public function reset_cb(param1:String) : void
      {
         var _loc2_:Object = null;
         this.char_Arr = [];
         for each(_loc2_ in Central.main.getMainChar().bloodline)
         {
            this.char_Arr.push(_loc2_);
         }
         if(param1 == "SECRET1" || param1 == "SECRET2")
         {
            this["panelMC"].gotoAndStop("SE");
            this["treeMC"].gotoAndStop("secret1");
            this["treeDescMC"].gotoAndStop("SE");
            this["treePriceMC"].gotoAndStop("SE");
            this["panelMC"]["lbl_secret"].text = Central.main.langLib.btnTxt(ButtonData.SECRET);
            Central.main.initButton(this["panelMC"]["btnBloodline"],this.eventBtnBL,ButtonData.EXTREME);
            this.clearSEList();
            this.updateSEList();
         }
         else
         {
            this["panelMC"].gotoAndStop("BL");
            this["treeMC"].gotoAndStop("bloodline1");
            this["treeDescMC"].gotoAndStop("BL");
            this["treePriceMC"].gotoAndStop("BL");
            this["panelMC"]["lbl_bloodline"].text = Central.main.langLib.btnTxt(ButtonData.EXTREME);
            Central.main.initButton(this["panelMC"]["btnSecret"],this.eventBtnSE,ButtonData.SECRET);
            this.clearBLList();
            this.updateBLList();
         }
      }
      
      private function onDesc() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         this.stop();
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
         this.fix_Arr = [{
            "skill_id":1023,
            "bloodline_id":1,
            "mc":"0"
         },{
            "skill_id":1024,
            "bloodline_id":1,
            "mc":"1"
         },{
            "skill_id":1019,
            "bloodline_id":1,
            "mc":"2"
         },{
            "skill_id":1020,
            "bloodline_id":1,
            "mc":"3"
         },{
            "skill_id":1021,
            "bloodline_id":1,
            "mc":"4"
         },{
            "skill_id":1022,
            "bloodline_id":1,
            "mc":"5"
         },{
            "skill_id":1007,
            "bloodline_id":2,
            "mc":"0"
         },{
            "skill_id":1025,
            "bloodline_id":2,
            "mc":"1"
         },{
            "skill_id":1008,
            "bloodline_id":2,
            "mc":"2"
         },{
            "skill_id":1026,
            "bloodline_id":2,
            "mc":"3"
         },{
            "skill_id":1009,
            "bloodline_id":2,
            "mc":"4"
         },{
            "skill_id":1010,
            "bloodline_id":2,
            "mc":"5"
         },{
            "skill_id":1027,
            "bloodline_id":3,
            "mc":"0"
         },{
            "skill_id":1004,
            "bloodline_id":3,
            "mc":"1"
         },{
            "skill_id":1005,
            "bloodline_id":3,
            "mc":"2"
         },{
            "skill_id":1028,
            "bloodline_id":3,
            "mc":"3"
         },{
            "skill_id":1029,
            "bloodline_id":3,
            "mc":"4"
         },{
            "skill_id":1006,
            "bloodline_id":3,
            "mc":"5"
         },{
            "skill_id":1015,
            "bloodline_id":4,
            "mc":"0"
         },{
            "skill_id":1016,
            "bloodline_id":4,
            "mc":"1"
         },{
            "skill_id":1030,
            "bloodline_id":4,
            "mc":"2"
         },{
            "skill_id":1031,
            "bloodline_id":4,
            "mc":"3"
         },{
            "skill_id":1017,
            "bloodline_id":4,
            "mc":"4"
         },{
            "skill_id":1018,
            "bloodline_id":4,
            "mc":"5"
         },{
            "skill_id":1032,
            "bloodline_id":5,
            "mc":"0"
         },{
            "skill_id":1013,
            "bloodline_id":5,
            "mc":"1"
         },{
            "skill_id":1014,
            "bloodline_id":5,
            "mc":"2"
         },{
            "skill_id":1033,
            "bloodline_id":6,
            "mc":"0"
         },{
            "skill_id":1002,
            "bloodline_id":6,
            "mc":"1"
         },{
            "skill_id":1003,
            "bloodline_id":6,
            "mc":"2"
         },{
            "skill_id":1034,
            "bloodline_id":7,
            "mc":"0"
         },{
            "skill_id":1011,
            "bloodline_id":7,
            "mc":"1"
         },{
            "skill_id":1012,
            "bloodline_id":7,
            "mc":"2"
         },{
            "skill_id":1035,
            "bloodline_id":8,
            "mc":"0"
         },{
            "skill_id":1000,
            "bloodline_id":8,
            "mc":"1"
         },{
            "skill_id":1001,
            "bloodline_id":8,
            "mc":"2"
         },{
            "skill_id":1036,
            "bloodline_id":9,
            "mc":"0"
         },{
            "skill_id":1037,
            "bloodline_id":9,
            "mc":"1"
         },{
            "skill_id":1038,
            "bloodline_id":9,
            "mc":"2"
         },{
            "skill_id":1041,
            "bloodline_id":10,
            "mc":"0"
         },{
            "skill_id":1042,
            "bloodline_id":10,
            "mc":"1"
         },{
            "skill_id":1043,
            "bloodline_id":10,
            "mc":"2"
         },{
            "skill_id":1044,
            "bloodline_id":10,
            "mc":"3"
         },{
            "skill_id":1045,
            "bloodline_id":10,
            "mc":"4"
         },{
            "skill_id":1046,
            "bloodline_id":10,
            "mc":"5"
         },{
            "skill_id":1047,
            "bloodline_id":11,
            "mc":"0"
         },{
            "skill_id":1048,
            "bloodline_id":11,
            "mc":"1"
         },{
            "skill_id":1049,
            "bloodline_id":11,
            "mc":"2"
         },{
            "skill_id":1050,
            "bloodline_id":11,
            "mc":"3"
         },{
            "skill_id":1051,
            "bloodline_id":11,
            "mc":"4"
         },{
            "skill_id":1052,
            "bloodline_id":11,
            "mc":"5"
         }];
         this["btnExit"].addEventListener(MouseEvent.CLICK,this.hide);
         this["btnHelp"].addEventListener(MouseEvent.CLICK,this.gotoHelpPage);
         this["btnHelp"].visible = false;
         Central.main.initButton(this["btnEnter"],this.eventBtnEnter,ButtonData.GO);
         this["lbl_title"].text = Central.main.langLib.titleTxt(TitleData.BLOODLINE);
         this["BLDescTxt"].text = Central.main.langLib.get(778);
         this["BLReqTxt"].htmlText = Central.main.langLib.get(779);
         this["BLHaveTxt"].text = Central.main.langLib.get(780);
         this["SEDescTxt"].text = Central.main.langLib.get(781);
         this["SEReqTxt"].htmlText = Central.main.langLib.get(782);
         this["SEHaveTxt"].text = Central.main.langLib.get(783);
         this["lbl_table_bloodline"].text = Central.main.langLib.titleTxt(TitleData.EXTREMETALENT);
         this["lbl_table_secret"].text = Central.main.langLib.titleTxt(TitleData.SECRETTALENT);
         this["lbl_table_desc"].text = Central.main.langLib.titleTxt(TitleData.DESCRIPTION);
         this["lbl_table_require"].text = Central.main.langLib.titleTxt(TitleData.REQUIREMENT);
         this["lbl_table_youhave"].text = Central.main.langLib.titleTxt(TitleData.YOUCANHAVE);
      }
      
      private function disableButton(param1:*, param2:Function, param3:String = null) : void
      {
         param1.stop();
         param1["clickMask"].buttonMode = false;
         param1.gotoAndStop(1);
         param1.removeEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         param1.addEventListener(MouseEvent.MOUSE_OUT,this.onDisableButtonHover);
         param1.removeEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         param1.addEventListener(MouseEvent.MOUSE_OVER,this.onDisableButtonHover);
         if(param1.hasEventListener(MouseEvent.CLICK))
         {
            param1.removeEventListener(MouseEvent.CLICK,param2);
         }
         if(param3 != null && param3 != "")
         {
            param1["txt"].text = Central.main.langLib.btnTxt(param3);
         }
         if(param3 == "")
         {
            param1["txt"].text = "";
         }
         param1.filters = [this.dimFilter];
      }
      
      private function onDisableButtonHover(param1:MouseEvent) : void
      {
         param1.currentTarget.gotoAndStop(1);
      }
      
      private function gotoHelpPage(param1:MouseEvent) : void
      {
         Central.main.gotoURL("http://www.ninjasaga.cc/game-info/talent-tutorial.php","_blank");
      }
      
      private function addDynamicTooltip(param1:MovieClip, param2:Object) : void
      {
         var _loc3_:String = String("<font size=\'12\'><b>" + param2.name + "</b><br>" + param2.description + "</font>");
         Central.main.showDynamicTooltip(param1,_loc3_);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame61() : *
      {
         this.stop();
         this.onDesc();
      }
      
      internal function frame65() : *
      {
         this.stop();
         this.onShow();
      }
   }
}

