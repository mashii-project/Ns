package arena_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol477")]
   public dynamic class popup_select_mode_ani_159 extends MovieClip
   {
      
      public var btnClose:SimpleButton;
      
      public var panelMc:MovieClip;
      
      public function popup_select_mode_ani_159()
      {
         addFrameScript(0,this.frame1,9,this.frame10,28,this.frame29);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         MovieClip(parent.parent).onShowSelectMode(this);
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

