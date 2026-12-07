package hunting_house2_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol194")]
   public dynamic class boss_detail_mc_48 extends MovieClip
   {
      
      public var timeTxt:TextField;
      
      public var cc:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var returntxt:TextField;
      
      public var detailMc0:MovieClip;
      
      public var detailMc1:MovieClip;
      
      public var attackBtn:MovieClip;
      
      public var huntingPassMc:MovieClip;
      
      public var numtxt:TextField;
      
      public function boss_detail_mc_48()
      {
         addFrameScript(0,this.frame1,2,this.frame3);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
         MovieClip(parent.parent.parent).ShowBossDetail(this);
      }
      
      internal function frame3() : *
      {
         stop();
         MovieClip(parent.parent.parent).ShowBossDetail(this);
      }
   }
}

