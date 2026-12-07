package clan_panel_fla
{
   import adobe.utils.*;
   import fl.controls.EnhancedTextArea;
   import flash.accessibility.*;
   import flash.desktop.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.globalization.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.sensors.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.engine.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1247")]
   public dynamic class panel_clan_profile_147 extends MovieClip
   {
      
      public var member_3:MovieClip;
      
      public var idTxt:TextField;
      
      public var txt_Temple_Lv:TextField;
      
      public var txt_Ramen_Description:TextField;
      
      public var Mc_Ramen:MovieClip;
      
      public var member_1:MovieClip;
      
      public var pageTxt:TextField;
      
      public var lbl_name:TextField;
      
      public var clanTokenTitle:TextField;
      
      public var txt_TraniningHall_Description:TextField;
      
      public var txt_HotSpring_Lv:TextField;
      
      public var logBtn:MovieClip;
      
      public var changeNameMc:MovieClip;
      
      public var MC_ClanGold_ToolTip:MovieClip;
      
      public var txt_Ramen_Lv:TextField;
      
      public var Mc_TraniningHall:MovieClip;
      
      public var member_12:MovieClip;
      
      public var goldTxt:TextField;
      
      public var announcementBtn:MovieClip;
      
      public var member_11:MovieClip;
      
      public var Mc_HotSpring:MovieClip;
      
      public var memberListBtn:MovieClip;
      
      public var member_10:MovieClip;
      
      public var reputationTxt:TextField;
      
      public var lbl_temple:TextField;
      
      public var lbl_ramen:TextField;
      
      public var nextPageBtn:SimpleButton;
      
      public var faqBtn:MovieClip;
      
      public var rewardBtn:MovieClip;
      
      public var donateBtn:MovieClip;
      
      public var inviteBtn:MovieClip;
      
      public var memberSlotBtn:MovieClip;
      
      public var memberTxt:TextField;
      
      public var masterNameTxt:TextField;
      
      public var lbl_total_member:TextField;
      
      public var lbl_clan_name:TextField;
      
      public var totalMemberTxt:TextField;
      
      public var saveBtn:MovieClip;
      
      public var txt_Temple_Description:TextField;
      
      public var member_8:MovieClip;
      
      public var removeBtn:MovieClip;
      
      public var lbl_level:TextField;
      
      public var chatDisplayMc:EnhancedTextArea;
      
      public var txt_HotSpring_Description:TextField;
      
      public var profileBtn:MovieClip;
      
      public var member_9:MovieClip;
      
      public var lbl_donation_token:TextField;
      
      public var addMemberMc:MovieClip;
      
      public var clanTokenTooltip:MovieClip;
      
      public var donateTokenBtn:MovieClip;
      
      public var quitBtn:MovieClip;
      
      public var dismissBtn:MovieClip;
      
      public var lbl_clan_id:TextField;
      
      public var changeNameBtn:MovieClip;
      
      public var tokenTxt:TextField;
      
      public var petDisplayHolder:MovieClip;
      
      public var member_6:MovieClip;
      
      public var lbl_donation:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var lbl_clan_gold:TextField;
      
      public var Mc_Temple:MovieClip;
      
      public var groupIcon:MovieClip;
      
      public var member_7:MovieClip;
      
      public var member_4:MovieClip;
      
      public var recruitMc:MovieClip;
      
      public var lbl_hot_spring:TextField;
      
      public var lbl_clan_master:TextField;
      
      public var member_5:MovieClip;
      
      public var lbl_stamina:TextField;
      
      public var donateTokenMc:MovieClip;
      
      public var donateMc:MovieClip;
      
      public var txt_TraniningHall_Lv:TextField;
      
      public var nameTxt:TextField;
      
      public var historyTxt:EnhancedTextArea;
      
      public var prevPageBtn:SimpleButton;
      
      public var lbl_total:TextField;
      
      public var member_2:MovieClip;
      
      public var lbl_training_hall:TextField;
      
      public var lbl_reputation:TextField;
      
      public var __setPropDict:Dictionary = new Dictionary(true);
      
      public var __lastFrameProp:int = -1;
      
      public function panel_clan_profile_147()
      {
         addFrameScript(0,this.frame1,10,this.frame11,15,this.frame16,21,this.frame22,25,this.frame26);
         super();
         addEventListener(Event.FRAME_CONSTRUCTED,this.__setProp_handler,false,0,true);
      }
      
      internal function __setProp_chatDisplayMc_panel_clan_profile_dynamic_text_15(param1:int) : *
      {
         if(this.chatDisplayMc != null && param1 >= 16 && param1 <= 20 && (this.__setPropDict[this.chatDisplayMc] == undefined || !(int(this.__setPropDict[this.chatDisplayMc]) >= 16 && int(this.__setPropDict[this.chatDisplayMc]) <= 20)))
         {
            this.__setPropDict[this.chatDisplayMc] = param1;
            try
            {
               this.chatDisplayMc["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            }
            this.chatDisplayMc.condenseWhite = false;
            this.chatDisplayMc.editable = false;
            this.chatDisplayMc.enabled = true;
            this.chatDisplayMc.horizontalScrollPolicy = "off";
            this.chatDisplayMc.htmlText = "";
            this.chatDisplayMc.maxChars = 0;
            this.chatDisplayMc.restrict = "";
            this.chatDisplayMc.text = "";
            this.chatDisplayMc.verticalScrollPolicy = "auto";
            this.chatDisplayMc.visible = true;
            this.chatDisplayMc.wordWrap = true;
            try
            {
               this.chatDisplayMc["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      internal function __setProp_historyTxt_panel_clan_profile_dynamic_text_25(param1:int) : *
      {
         if(this.historyTxt != null && param1 >= 26 && param1 <= 30 && (this.__setPropDict[this.historyTxt] == undefined || !(int(this.__setPropDict[this.historyTxt]) >= 26 && int(this.__setPropDict[this.historyTxt]) <= 30)))
         {
            this.__setPropDict[this.historyTxt] = param1;
            try
            {
               this.historyTxt["componentInspectorSetting"] = true;
            }
            catch(e:Error)
            {
            }
            this.historyTxt.condenseWhite = false;
            this.historyTxt.editable = false;
            this.historyTxt.enabled = true;
            this.historyTxt.horizontalScrollPolicy = "off";
            this.historyTxt.htmlText = "";
            this.historyTxt.maxChars = 0;
            this.historyTxt.restrict = "";
            this.historyTxt.text = "";
            this.historyTxt.verticalScrollPolicy = "auto";
            this.historyTxt.visible = true;
            this.historyTxt.wordWrap = true;
            try
            {
               this.historyTxt["componentInspectorSetting"] = false;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      internal function __setProp_handler(param1:Object) : *
      {
         var _loc2_:int = currentFrame;
         if(this.__lastFrameProp == _loc2_)
         {
            return;
         }
         this.__lastFrameProp = _loc2_;
         this.__setProp_chatDisplayMc_panel_clan_profile_dynamic_text_15(_loc2_);
         this.__setProp_historyTxt_panel_clan_profile_dynamic_text_25(_loc2_);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame11() : *
      {
         stop();
         MovieClip(this.parent).onClanProfile();
      }
      
      internal function frame16() : *
      {
         stop();
         MovieClip(this.parent).onAnnouncement();
      }
      
      internal function frame22() : *
      {
         stop();
         MovieClip(this.parent).onMemberList();
      }
      
      internal function frame26() : *
      {
         stop();
         MovieClip(parent).onClanHistory();
      }
   }
}

