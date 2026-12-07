package mission_01_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol172")]
   public dynamic class _2_popup_enough_token_anicopy_11 extends MovieClip
   {
      
      public var elementMc:MovieClip;
      
      public function _2_popup_enough_token_anicopy_11()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,49,this.frame50);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         MovieClip(parent.parent).onShowElement(this);
      }
      
      internal function frame50() : *
      {
         this.gotoAndStop("idle");
         MovieClip(parent.parent).callFinish();
      }
   }
}

