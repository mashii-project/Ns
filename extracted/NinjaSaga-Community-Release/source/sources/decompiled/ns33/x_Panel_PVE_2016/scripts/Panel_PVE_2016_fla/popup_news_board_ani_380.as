package Panel_PVE_2016_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol290")]
   public dynamic class popup_news_board_ani_380 extends MovieClip
   {
      
      public var newsTxt:TextField;
      
      public function popup_news_board_ani_380()
      {
         addFrameScript(0,this.frame1,13,this.frame14,49,this.frame50);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         MovieClip(parent.parent).onShowServerMessage(this);
      }
      
      internal function frame50() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

