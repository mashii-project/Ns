package popup_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol132")]
   public dynamic class popup_mailbox_mc_1 extends MovieClip
   {
      
      public var mailboxMc:MovieClip;
      
      public var lbl_mailBox_desc:TextField;
      
      public var contentMc:MovieClip;
      
      public var lbl_mailBox_title:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var listMc:MovieClip;
      
      public function popup_mailbox_mc_1()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,10,this.frame11);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(this.parent).onMailList();
      }
      
      internal function frame11() : *
      {
         MovieClip(this.parent).onMailContent();
      }
   }
}

