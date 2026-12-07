package Halloween_battle_2016_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol467")]
   public dynamic class popup_Trap_the_mouse_ani_1 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public function popup_Trap_the_mouse_ani_1()
      {
         addFrameScript(0,this.frame1,19,this.frame20,28,this.frame29,53,this.frame54,54,this.frame55);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame20() : *
      {
         MovieClip(parent).onShow(this);
      }
      
      internal function frame29() : *
      {
         this.stop();
      }
      
      internal function frame54() : *
      {
         MovieClip(parent).onExit();
      }
      
      internal function frame55() : *
      {
         gotoAndStop("idle");
      }
   }
}

