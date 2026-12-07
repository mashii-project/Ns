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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol294")]
   public dynamic class panel_privateRoom_mc_309 extends MovieClip
   {
      
      public var teamA_1:MovieClip;
      
      public var detailBox:MovieClip;
      
      public var teamA_2:MovieClip;
      
      public var loadingShuffleMc:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var teamBMC:MovieClip;
      
      public var serverMessage_mc:MovieClip;
      
      public var teamA_0:MovieClip;
      
      public function panel_privateRoom_mc_309()
      {
         addFrameScript(0,this.frame1,5,this.frame6,22,this.frame23,39,this.frame40);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent).onReadyWaitingRoom();
      }
      
      internal function frame23() : *
      {
         this.stop();
      }
      
      internal function frame40() : *
      {
         MovieClip(parent).onCloseWaiting();
         this.gotoAndStop("idle");
      }
   }
}

