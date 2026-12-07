package clan_panel_fla
{
   import adobe.utils.*;
   import fl.containers.ScrollPane;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1216")]
   public dynamic class panel_recruit_clan_member_189 extends MovieClip
   {
      
      public var request_8:MovieClip;
      
      public var lbl_recruit_friend:TextField;
      
      public var friendListPanel:ScrollPane;
      
      public var btn_requestlist:MovieClip;
      
      public var pageTxt:TextField;
      
      public var lbl_name:TextField;
      
      public var noFriendTxt:TextField;
      
      public var lbl_invite_clan_member:TextField;
      
      public var lbl_enter:TextField;
      
      public var lbl_id:TextField;
      
      public var request_4:MovieClip;
      
      public var request_5:MovieClip;
      
      public var nextPageBtn:SimpleButton;
      
      public var inviteHelp_btn:MovieClip;
      
      public var inviteBtn:MovieClip;
      
      public var lbl_find_member:TextField;
      
      public var request_6:MovieClip;
      
      public var lbl_invite_from:TextField;
      
      public var lbl_acceptmembetrequest:TextField;
      
      public var request_7:MovieClip;
      
      public var lbl_level:TextField;
      
      public var totalTxt:TextField;
      
      public var request_1:MovieClip;
      
      public var btn_reject:MovieClip;
      
      public var lbl_request:TextField;
      
      public var request_2:MovieClip;
      
      public var lbl_invite_by:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var charIdTxt:TextField;
      
      public var request_3:MovieClip;
      
      public var btn_rejectall:MovieClip;
      
      public var friendListBtn:MovieClip;
      
      public var friendBtn:MovieClip;
      
      public var lbl_skill:TextField;
      
      public var btn_accept:MovieClip;
      
      public var prevPageBtn:SimpleButton;
      
      public function panel_recruit_clan_member_189()
      {
         addFrameScript(0,this.frame1,6,this.frame7,10,this.frame11,16,this.frame17);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame7() : *
      {
         stop();
         MovieClip(parent.parent).onShowRecruit();
      }
      
      internal function frame11() : *
      {
         stop();
         MovieClip(parent.parent).onShowFriendList();
      }
      
      internal function frame17() : *
      {
         stop();
         MovieClip(parent.parent).onShowAcceptRequestList();
      }
   }
}

