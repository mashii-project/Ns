package ninjasaga.linkage
{
   import com.utils.Delegate;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.AppData;

   // GENJUTSU: the free Ninja Emblem trial (server App\Support\EmblemTrial). The game's own trial
   // popup offers it at start (extraData.claim_fowte, days in extraData.trial_emblem_days) and
   // reminds in its last days (extraData.trial_emblem_expire_time); the Facebook "FoTW" texts with
   // USD renewals are gone. Taking it: SpecialReward.claimTrialEmblem, then the game reloads.
   // The panel file swf/panels/popup_trial_emblem.swf is a stub the build makes: this class and
   // its art live in this shell.
   [Embed(source="/_assets/assets.swf", symbol="symbol1243")]
   public class TrialEmblemPanel extends MovieClip
   {

      public var panel:MovieClip;

      public var panelMC:MovieClip;

      internal var day:int;

      internal var link:String = "http://www.ninjasaga.com/ninja-emblem/comparsion.php";

      internal var wranning:String;

      internal var upperWord:String;

      internal var minWord:String;

      internal var lowerWord:String;

      internal var buttonWord:String;

      internal var expedWord:String;

      internal var mc:MovieClip;

      internal var isZh:Boolean = AppData.lang == AppData.ZH;

      public function TrialEmblemPanel()
      {
         super();
         addFrameScript(0,this.frame1,6,this.frame7,8,this.frame9,28,this.frame29);
      }

      private function initBtnAText() : void
      {
         this.mc["titleTxt"].text = "Free Emblem"; // GENJUTSU
         this.mc["titleTxt"].mouseEnabled = false; // GENJUTSU: its box lay over the top half of the X
         this.mc["onlyOne"].text = this.upperWord;
         this.mc["totalValueTxt"].text = this.minWord;
         this.centreLine(this.mc["totalValueTxt"] as TextField); // GENJUTSU
         this.mc["day"].text = this.isZh ? "天後失效" : "Days";
         this.mc["expirWLbl"].text = this.wranning;
         this.mc["expriedDaysRemainTxt"].text = Math.abs(this.day) + (this.isZh ? " 日" : " Days");
         this.mc["expirWLbl2"].text = this.lowerWord;
         this.mc["expirWLbl3"].text = this.expedWord;
         Central.main.disableButton(this.mc["newStartBtn"],this.getEmblem,this.buttonWord);
         Central.main.initButton(this.mc["newStartBtn"],this.getEmblem,this.buttonWord);
         this.centreLabel(this.mc["newStartBtn"]); // GENJUTSU
         Central.main.disableButton(this.mc["removeBtn"],this.onClickRemove,this.isZh ? "不再廷長使用" : "Not Renew");
         Central.main.initButton(this.mc["removeBtn"],this.onClickRemove,this.isZh ? "不再廷長使用" : "Not Renew");
         this.mc["btnClose"].removeEventListener(MouseEvent.CLICK,this.onClickHide);
         this.mc["btnClose"].addEventListener(MouseEvent.CLICK,this.onClickHide);
         this.mc["btnHelp_0"].removeEventListener(MouseEvent.CLICK,this.onClickInfo);
         this.mc["btnHelp_0"].addEventListener(MouseEvent.CLICK,this.onClickInfo);
         this.mc["emblemMC"].visible = !Central.main.isTrailEmblem;
         this.mc["day"].visible = Central.main.isTrailEmblem && this.day >= 0;
         this.mc["effectMC"].visible = Central.main.isTrailEmblem && this.day < 0;
         this.mc["expriedDaysRemainTxt"].visible = Central.main.isTrailEmblem && this.day < 0 && !Central.main.isExpired;
         this.mc["totalDay"].visible = Central.main.isTrailEmblem;
         this.mc["expirWLbl"].visible = Central.main.isTrailEmblem && !Central.main.isExpired;
         this.mc["expirWLbl2"].visible = !Central.main.isTrailEmblem && !Central.main.isExpired;
         this.mc["expirWLbl3"].visible = Central.main.isTrailEmblem;
         // GENJUTSU: the help button only led to the Store (as the main button does) and sat on
         // the end of the main button's centred label
         this.mc["btnHelp_0"].visible = false;
         this.mc["removeBtn"].visible = Central.main.isExpired;
         this.mc["totalDay"].htmlText = this.day >= 0 ? "<font color=\'#000000\'>" + this.day + "</font>" : (this.isZh ? "<font color=\'#FFFFFF\'>已逾期</font>" : "<font color=\'#FFFFFF\'>Expired</font>");
      }

      // GENJUTSU: the button's label field is laid out for 3.3's long text; our short labels stood
      // at the button's right end. The field shrinks to its text and goes to the middle.
      private function centreLabel(param1:MovieClip) : void
      {
         var _loc2_:TextField = null;
         var _loc3_:Rectangle = null;
         try
         {
            _loc2_ = param1["txt"] as TextField;
            _loc3_ = param1["clickMask"].getBounds(param1);
            if(_loc2_ != null && _loc3_.width > 0)
            {
               _loc2_.wordWrap = false;
               _loc2_.autoSize = TextFieldAutoSize.LEFT;
               _loc2_.x = _loc3_.x + (_loc3_.width - _loc2_.width) / 2;
            }
         }
         catch(e:Error)
         {
         }
      }

      // GENJUTSU: the red band's field is two lines high; one line of text goes to its middle.
      private var gjBandY:Number = NaN;

      private function centreLine(param1:TextField) : void
      {
         try
         {
            if(isNaN(this.gjBandY))
            {
               this.gjBandY = param1.y;
            }
            param1.y = this.gjBandY + (param1.numLines <= 1 ? Math.max(0,(param1.height - param1.textHeight) / 2 - 2) : 0);
         }
         catch(e:Error)
         {
         }
      }

      public function show() : void
      {
         this.gotoAndPlay("show"); // GENJUTSU: no stray trace
      }

      public function onShow(param1:MovieClip) : void
      {
         this.day = this.calDay();
         this.calFree();
         this.mc = param1["panelMC"];
         this.initBtnAText();
      }

      private function onClickHide(param1:MouseEvent) : void
      {
         this.gotoAndPlay("idle");
         if(!Central.main.isExpired)
         {
            Central.main.proc.streamStartEvents();
         }
      }

      private function onClickInfo(param1:MouseEvent) : void
      {
         Central.main.gotoURL(this.link,"_blank");
      }

      private function calDay() : int
      {
         if(Central.main.isExpired)
         {
            return -1;
         }
         var _loc1_:int = int(Central.main.extraData.trial_emblem_expire_time);
         var _loc2_:int = Math.round(_loc1_ / (24 * 60 * 60));
         if(_loc2_ == 0)
         {
            return 1;
         }
         return _loc2_;
      }

      private function getEmblem(param1:MouseEvent) : void
      {
         if(!Central.main.isExpired && Boolean(Central.main.extraData.claim_fowte))
         {
            Central.main.showAmfLoading();
            Central.main.amfClient.service("SpecialReward.claimTrialEmblem",[Account.getAccountSessionKey(),1,Central.main.getHash("1")],this.getEmblemResponse);
         }
         else
         {
            Central.main.callJS("PopupPurchaseTrialEmblem");
         }
      }

      private function getEmblemResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.extraData.claim_fowte = 0; // GENJUTSU: taken; the game reloads as an Emblem account
            Central.main.callJS("refreshNS");
         }
      }

      private function calFree() : void
      {
         // GENJUTSU: this server's texts (the free trial, its reminder, the Store)
         var days:int = int(Central.main.extraData != null ? Central.main.extraData.trial_emblem_days : 0);
         if(days <= 0)
         {
            days = 7;
         }
         this.wranning = "";
         this.expedWord = "";
         if(Central.main.extraData != null && Central.main.extraData.claim_fowte == 1)
         {
            this.upperWord = "Try the Ninja Emblem free for " + days + " days!";
            this.minWord = "Every Emblem benefit, no payment";
            this.lowerWord = "*One free trial per account.\n**It ends by itself: nothing is charged or deleted.";
            this.buttonWord = "Get It Free"; // short: the help button sits on the label's end
            // GENJUTSU: the welcome Free Tokens come with it (server App\Support\FreeTokens)
            if(int(Central.main.extraData.free_token_gift) > 0)
            {
               this.minWord = "Plus " + int(Central.main.extraData.free_token_gift) + " Free Tokens as a gift"; // (one line: a longer text wraps out of the red band)
               this.lowerWord = "*One free trial per account. Nothing is charged or deleted.\n**Free Tokens not spent within " + int(Central.main.extraData.free_token_gift_days) + " days are gone.";
            }
         }
         else if(Central.main.extraData != null && Boolean(Central.main.extraData.trial_emblem_expire_time))
         {
            this.upperWord = "Your free Emblem ends in " + this.day + (this.day == 1 ? " day" : " days");
            this.minWord = "Keep every Emblem benefit for good";
            this.lowerWord = "*Your ninjas, jutsu and items stay yours.\n**Extra ninjas wait locked until you get the Emblem.";
            this.buttonWord = "Buy Emblem";
         }
         else
         {
            this.upperWord = "Get the Ninja Emblem";
            this.minWord = "Every Emblem benefit for good";
            this.lowerWord = "";
            this.buttonWord = "Open Store";
         }
      }

      private function onClickRemove(param1:MouseEvent) : void
      {
         Central.main.showDeleteConfirmation(this.isZh ? "你確定刪除關於試用忍者紋章用戶的所有權限嗎?\n(請輸入\"DELETE\")" : "Are you sure to remove all the benefits and privileges provided by Trial Emblem?\n(Please enter \"Delete\")",Delegate.create(this,this.amfDeletePromptSecurity),new Function());
      }

      public function amfDeletePromptSecurity() : void
      {
         if(Central.main.accRegActiveStatus == Central.main.ACC_REG_ACTIVE_STATUS_ACTIVE)
         {
            Central.main.showSecurityPasswordConfirmation(Central.main.langLib.get(1813),this.comfirmRemoveTrailEmblem,this.getEmblem,true);
         }
         else
         {
            Central.main.showSecurityPasswordSignupInvitation(Central.main.langLib.get(1812),this.comfirmRemoveTrailEmblem,this.getEmblem,true,true);
         }
      }

      private function comfirmRemoveTrailEmblem(param1:String = "") : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.deleteCharactersOnRemoveTrialEmblem",[Central.main.account.getAccountSessionKey(),param1],this.removeTrailEmblemResponse);
      }

      private function removeTrailEmblemResponse(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Central.main.hideAmfLoading();
            if(param1.msg)
            {
               switch(param1.msg)
               {
                  case "wrong_password":
                     Central.main.showInfo(Central.main.langLib.get(1823));
                     break;
                  case "not_registered":
                     Central.main.showInfo("Not Registered");
               }
            }
            else
            {
               Central.main.callJS("refreshNS");
            }
         }
      }

      internal function frame1() : *
      {
         this.stop();
      }

      internal function frame7() : *
      {
         this.onShow(this);
      }

      internal function frame9() : *
      {
         this.stop();
      }

      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

