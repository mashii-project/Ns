package popup_reset_skill_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol319")]
   public dynamic class graphic_reset_item_146 extends MovieClip
   {
      
      public var IconMc:MovieClip;
      
      public function graphic_reset_item_146()
      {
         addFrameScript(0,this.frame1,4,this.frame5,15,this.frame16,23,this.frame24,31,this.frame32,39,this.frame40);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent.parent.parent).updateBuyItemDisplay();
         stop();
      }
      
      internal function frame16() : *
      {
         MovieClip(parent.parent.parent.parent).updateBuyItemDisplay();
      }
      
      internal function frame24() : *
      {
         this.stop();
      }
      
      internal function frame32() : *
      {
         MovieClip(parent.parent.parent.parent).updateBuyItemDisplay();
      }
      
      internal function frame40() : *
      {
         this.stop();
      }
   }
}

