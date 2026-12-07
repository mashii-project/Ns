package popup_fla
{
   import adobe.utils.*;
   import fl.controls.UIScrollBar;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol131")]
   public dynamic class mailbox_mail_content_mc_9 extends MovieClip
   {
      
      public var dateTxt:TextField;
      
      public var deleteBtn:MovieClip;
      
      public var scrollBar:UIScrollBar;
      
      public var actionHolder:MovieClip;
      
      public var bodyTxt:TextField;
      
      public var senderTxt:TextField;
      
      public var titleTxt:TextField;
      
      public var backBtn:MovieClip;
      
      public function mailbox_mail_content_mc_9()
      {
         super();
         this.__setProp_scrollBar_mailbox_mail_content_mc_contents_0();
      }
      
      internal function __setProp_scrollBar_mailbox_mail_content_mc_contents_0() : *
      {
         try
         {
            this.scrollBar["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.scrollBar.direction = "vertical";
         this.scrollBar.scrollTargetName = "bodyTxt";
         this.scrollBar.visible = true;
         try
         {
            this.scrollBar["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
   }
}

