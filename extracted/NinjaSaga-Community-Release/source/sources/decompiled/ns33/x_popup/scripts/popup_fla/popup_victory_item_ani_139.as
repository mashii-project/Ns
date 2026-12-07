package popup_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol429")]
   public dynamic class popup_victory_item_ani_139 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_victory_item_ani_139()
      {
         super();
         addFrameScript(0,this.frame1,8,this.frame9,26,this.frame27);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent).onShowBonusReward();
      }
      
      internal function frame27() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

