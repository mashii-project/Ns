package popup_emblemClaim_other_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol126")]
   public dynamic class popup_emblem_get_reward_ani_45 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public function popup_emblem_get_reward_ani_45()
      {
         super();
         addFrameScript(0,this.frame1,7,this.frame8,10,this.frame11,19,this.frame20);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame8() : *
      {
         MovieClip(parent.parent).onShowGetReward(this);
      }
      
      internal function frame11() : *
      {
         this.stop();
      }
      
      internal function frame20() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

