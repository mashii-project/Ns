package popup_emblemClaim_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol10")]
   public dynamic class token_fly_ani_61 extends MovieClip
   {
      
      public var tokenIcon:MovieClip;
      
      public function token_fly_ani_61()
      {
         addFrameScript(0,this.frame1,3,this.frame4,25,this.frame26);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame4() : *
      {
         MovieClip(parent.parent).onplayAni(this);
      }
      
      internal function frame26() : *
      {
         MovieClip(parent.parent).onUpdateToken();
         gotoAndStop("idle");
      }
   }
}

