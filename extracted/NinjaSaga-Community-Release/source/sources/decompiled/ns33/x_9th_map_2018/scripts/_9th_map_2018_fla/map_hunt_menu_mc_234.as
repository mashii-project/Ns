package _9th_map_2018_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol538")]
   public dynamic class map_hunt_menu_mc_234 extends MovieClip
   {
      
      public var ExchangePanelBtn:MovieClip;
      
      public var ForgePanelBtn:MovieClip;
      
      public var dragonHuntBtn:MovieClip;
      
      public var HuntingBossBtn:MovieClip;
      
      public var gashaponBtn:MovieClip;
      
      public var oldHuntingBossBtn:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var dataTxt:TextField;
      
      public function map_hunt_menu_mc_234()
      {
         super();
         addFrameScript(0,this.frame1,2,this.frame3,5,this.frame6);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame3() : *
      {
         this.stop();
         MovieClip(this.parent).onShowArenaMenu(this);
      }
      
      internal function frame6() : *
      {
         this.stop();
         MovieClip(this.parent).onShowArenaMenu(this);
      }
   }
}

