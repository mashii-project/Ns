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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol215")]
   public dynamic class popUP_expiryItem_mc_80 extends MovieClip
   {
      
      public var displayTxt:TextField;
      
      public var Icon0:MovieClip;
      
      public var Icon1:MovieClip;
      
      public var Icon2:MovieClip;
      
      public var noBtn:SimpleButton;
      
      public function popUP_expiryItem_mc_80()
      {
         addFrameScript(0,this.frame1,5,this.frame6);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
         MovieClip(parent).onShowBuyExpiryItem(this);
      }
   }
}

