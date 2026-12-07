package daily_login_3_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol285")]
   public dynamic class scratch_card_mc_20 extends MovieClip
   {
      
      public var idlePost:MovieClip;
      
      public var rewardListPost:MovieClip;
      
      public function scratch_card_mc_20()
      {
         super();
         addFrameScript(0,this.frame1,4,this.frame5,6,this.frame7,12,this.frame13,19,this.frame20,20,this.frame21,25,this.frame26,30,this.frame31,31,this.frame32,37,this.frame38,41,this.frame42);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent).onStandBy(this);
      }
      
      internal function frame7() : *
      {
         MovieClip(parent.parent).startNext(this);
      }
      
      internal function frame13() : *
      {
         MovieClip(parent.parent).resetScratch();
      }
      
      internal function frame20() : *
      {
         this.gotoAndStop("standBy");
      }
      
      internal function frame21() : *
      {
         MovieClip(parent.parent).startFlip(this);
      }
      
      internal function frame26() : *
      {
         MovieClip(parent.parent).onflip(this);
      }
      
      internal function frame31() : *
      {
         MovieClip(parent.parent).onRewardList(this);
      }
      
      internal function frame32() : *
      {
         MovieClip(parent.parent).startFlipBack(this);
      }
      
      internal function frame38() : *
      {
         MovieClip(parent.parent).onflipBack(this);
      }
      
      internal function frame42() : *
      {
         this.gotoAndStop("standBy");
      }
   }
}

