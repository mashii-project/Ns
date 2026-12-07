package Popup_Gauntlet_menu_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol517")]
   public dynamic class popup_halloween_package_ani_1 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_halloween_package_ani_1()
      {
         addFrameScript(0,this.frame1,7,this.frame8,13,this.frame14,21,this.frame22);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame8() : *
      {
         MovieClip(parent).onShow(this);
      }
      
      internal function frame14() : *
      {
         this.stop();
      }
      
      internal function frame22() : *
      {
         MovieClip(parent).gotoAndStop("idle");
         MovieClip(parent).onExit();
      }
   }
}

