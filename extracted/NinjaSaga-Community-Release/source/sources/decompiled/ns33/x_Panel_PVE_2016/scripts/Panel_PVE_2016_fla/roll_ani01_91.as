package Panel_PVE_2016_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol575")]
   public dynamic class roll_ani01_91 extends MovieClip
   {
      
      public var belowBtn:MovieClip;
      
      public var upperBtn:MovieClip;
      
      public var missionListMc:MovieClip;
      
      public function roll_ani01_91()
      {
         addFrameScript(0,this.frame1,1,this.frame2,3,this.frame4,4,this.frame5,6,this.frame7);
         super();
      }
      
      internal function frame1() : *
      {
         MovieClip(parent.parent.parent.parent).onShowLevelButton(0);
      }
      
      internal function frame2() : *
      {
         MovieClip(parent.parent.parent.parent).onShowLevelButton(1);
      }
      
      internal function frame4() : *
      {
         MovieClip(parent.parent.parent.parent).onShowLevelButton(2);
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent.parent.parent).onShowLevelButton(3);
      }
      
      internal function frame7() : *
      {
         MovieClip(parent.parent.parent.parent).onShowReturnButton();
         stop();
      }
   }
}

