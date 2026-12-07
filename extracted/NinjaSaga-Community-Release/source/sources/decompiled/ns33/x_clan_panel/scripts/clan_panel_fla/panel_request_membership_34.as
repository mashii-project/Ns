package clan_panel_fla
{
   import adobe.utils.*;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol327")]
   public dynamic class panel_request_membership_34 extends MovieClip
   {
      
      public var pageTxt:TextField;
      
      public var lbl_member:TextField;
      
      public var lbl_name:TextField;
      
      public var searchBtn:MovieClip;
      
      public var searchTxt:TextField;
      
      public var clan_1:MovieClip;
      
      public var clan_2:MovieClip;
      
      public var lbl_ranking:TextField;
      
      public var clan_3:MovieClip;
      
      public var lbl_request_remark:TextField;
      
      public var lbl_id:TextField;
      
      public var clan_4:MovieClip;
      
      public var nextPageBtn:SimpleButton;
      
      public var clan_5:MovieClip;
      
      public var clan_6:MovieClip;
      
      public var btn_sendrequest:MovieClip;
      
      public var clan_7:MovieClip;
      
      public var lbl_request_membership:TextField;
      
      public var clan_8:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var lbl_master:TextField;
      
      public var backBtn:MovieClip;
      
      public var lbl_reputation:TextField;
      
      public var prevPageBtn:SimpleButton;
      
      public function panel_request_membership_34()
      {
         addFrameScript(0,this.frame1,4,this.frame5);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent).onClanList();
      }
   }
}

