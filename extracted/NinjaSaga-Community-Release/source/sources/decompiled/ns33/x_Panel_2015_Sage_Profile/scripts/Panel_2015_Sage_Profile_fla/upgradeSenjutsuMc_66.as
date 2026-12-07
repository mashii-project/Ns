package Panel_2015_Sage_Profile_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol215")]
   public dynamic class upgradeSenjutsuMc_66 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public function upgradeSenjutsuMc_66()
      {
         addFrameScript(0,this.frame1,2,this.frame3,4,this.frame5);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame3() : *
      {
         stop();
         MovieClip(parent.parent).initUpgradePopup(this);
      }
      
      internal function frame5() : *
      {
         stop();
         MovieClip(parent.parent).initViewPopup(this);
      }
   }
}

