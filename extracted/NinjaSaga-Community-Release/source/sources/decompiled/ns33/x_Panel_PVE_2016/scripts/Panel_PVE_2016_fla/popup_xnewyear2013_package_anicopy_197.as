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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol831")]
   public dynamic class popup_xnewyear2013_package_anicopy_197 extends MovieClip
   {
      
      public var loadingwheel:MovieClip;
      
      public var panelMC:MovieClip;
      
      public function popup_xnewyear2013_package_anicopy_197()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,30,this.frame31);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent.parent).onShowInitRankingList();
      }
      
      internal function frame15() : *
      {
         this.stop();
      }
      
      internal function frame31() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

