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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol472")]
   public dynamic class map_shop_menu_mc_200 extends MovieClip
   {
      
      public var pvpshopBtn:MovieClip;
      
      public var clanShopBtn:MovieClip;
      
      public var styleshopBtn:MovieClip;
      
      public var fdshopBtn:MovieClip;
      
      public var challengeFriendBtn:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var pvpBtn:MovieClip;
      
      public var ComingMc:MovieClip;
      
      public function map_shop_menu_mc_200()
      {
         super();
         addFrameScript(0,this.frame1,2,this.frame3,5,this.frame6,9,this.frame10,13,this.frame14);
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
      
      internal function frame10() : *
      {
         this.stop();
         MovieClip(this.parent).onShowArenaMenu(this);
      }
      
      internal function frame14() : *
      {
         this.stop();
         MovieClip(this.parent).onShowArenaMenu(this);
      }
   }
}

