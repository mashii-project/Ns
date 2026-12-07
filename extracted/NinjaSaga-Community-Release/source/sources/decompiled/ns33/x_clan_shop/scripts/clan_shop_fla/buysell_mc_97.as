package clan_shop_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol271")]
   public dynamic class buysell_mc_97 extends MovieClip
   {
      
      public var displayTxt:TextField;
      
      public var requireTxt:TextField;
      
      public var clickMask:MovieClip;
      
      public var iconMc:MovieClip;
      
      public var buyBtn:MovieClip;
      
      public var noBtn:SimpleButton;
      
      public var lvTxt:TextField;
      
      public var newMc:MovieClip;
      
      public var quantityBox:MovieClip;
      
      public var goldMc:MovieClip;
      
      public var emblemMc:MovieClip;
      
      public var sellBtn:MovieClip;
      
      public var prestigeMc:MovieClip;
      
      public var tokenMc:MovieClip;
      
      public var tokenBtn:MovieClip;
      
      public function buysell_mc_97()
      {
         addFrameScript(0,this.frame1,6,this.frame7);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame7() : *
      {
         this.stop();
         MovieClip(parent).onShowBuySellQuantity(this);
      }
   }
}

