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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol406")]
   public dynamic class map_arena_menu_mc_182 extends MovieClip
   {
      
      public var lockMc:MovieClip;
      
      public var challengeFriendBtn:MovieClip;
      
      public var newMc:MovieClip;
      
      public var dailyDragonHuntMc:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var pvpBtn:MovieClip;
      
      public function map_arena_menu_mc_182()
      {
         super();
         addFrameScript(0,this.frame1,2,this.frame3);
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
   }
}

