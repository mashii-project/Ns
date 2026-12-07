package daily_login_4_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol368")]
   public dynamic class popup_daily_get_freeCard_ani_121 extends MovieClip
   {
      
      public var popUpPanelMc:MovieClip;
      
      public var FlyCard:MovieClip;
      
      public function popup_daily_get_freeCard_ani_121()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,24,this.frame25,39,this.frame40,40,this.frame41);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         MovieClip(parent.parent).onshowPopUpFreeCard(this);
      }
      
      internal function frame25() : *
      {
         MovieClip(parent.parent).startCardFly(this);
      }
      
      internal function frame40() : *
      {
         this.stop();
      }
      
      internal function frame41() : *
      {
      }
   }
}

