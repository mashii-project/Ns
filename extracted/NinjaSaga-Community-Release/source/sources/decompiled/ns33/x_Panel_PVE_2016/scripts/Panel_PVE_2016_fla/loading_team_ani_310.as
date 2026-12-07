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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol124")]
   public dynamic class loading_team_ani_310 extends MovieClip
   {
      
      public var panelMc:MovieClip;
      
      public function loading_team_ani_310()
      {
         addFrameScript(0,this.frame1,9,this.frame10,17,this.frame18);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame10() : *
      {
         MovieClip(parent.parent).onShowLoadingShuffle(this);
      }
      
      internal function frame18() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

