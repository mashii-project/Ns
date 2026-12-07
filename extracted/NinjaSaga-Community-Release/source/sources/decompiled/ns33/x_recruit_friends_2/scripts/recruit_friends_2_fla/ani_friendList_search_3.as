package recruit_friends_2_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol111")]
   public dynamic class ani_friendList_search_3 extends MovieClip
   {
      
      public var search:MovieClip;
      
      public function ani_friendList_search_3()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,13,this.frame14,24,this.frame25);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent.parent).initSearchBtn(this);
      }
      
      internal function frame14() : *
      {
         this.stop();
      }
      
      internal function frame25() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

