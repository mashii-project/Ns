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
   import ninjasaga.data.AppData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol242")]
   public dynamic class news_mc_59 extends MovieClip
   {
      
      public var newsTxt:TextField;
      
      public var lbl_news_title:TextField;
      
      public var graphicMc:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public function news_mc_59()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,3,this.frame4);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame2() : *
      {
         switch(AppData.type)
         {
            case AppData.RR:
               this.gotoAndStop(3);
               break;
            default:
               this.gotoAndStop(4);
         }
      }
      
      internal function frame3() : *
      {
         this.stop();
         MovieClip(this.parent).onShowNews();
      }
      
      internal function frame4() : *
      {
         this.stop();
         MovieClip(this.parent).onShowNews();
      }
   }
}

