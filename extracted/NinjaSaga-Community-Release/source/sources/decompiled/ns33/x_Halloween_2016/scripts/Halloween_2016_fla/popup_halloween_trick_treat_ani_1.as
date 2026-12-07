package Halloween_2016_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol297")]
   public dynamic class popup_halloween_trick_treat_ani_1 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_halloween_trick_treat_ani_1()
      {
         addFrameScript(0,this.frame1,8,this.frame9,12,this.frame13,31,this.frame32,32,this.frame33);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent).onShow(this);
      }
      
      internal function frame13() : *
      {
         this.stop();
      }
      
      internal function frame32() : *
      {
         MovieClip(parent).onExit();
      }
      
      internal function frame33() : *
      {
         gotoAndStop("idle");
      }
   }
}

