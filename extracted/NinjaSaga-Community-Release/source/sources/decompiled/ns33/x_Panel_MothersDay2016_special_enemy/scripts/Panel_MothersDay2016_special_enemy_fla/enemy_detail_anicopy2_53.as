package Panel_MothersDay2016_special_enemy_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol189")]
   public dynamic class enemy_detail_anicopy2_53 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function enemy_detail_anicopy2_53()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,24,this.frame25,35,this.frame36);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent.parent.parent).onShowPopup(this);
      }
      
      internal function frame15() : *
      {
         this.stop();
      }
      
      internal function frame25() : *
      {
         this.gotoAndStop("idle");
         MovieClip(parent.parent.parent).goBattle();
      }
      
      internal function frame36() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

