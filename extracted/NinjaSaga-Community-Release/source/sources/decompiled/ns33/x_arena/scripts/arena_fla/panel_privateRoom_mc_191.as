package arena_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol691")]
   public dynamic class panel_privateRoom_mc_191 extends MovieClip
   {
      
      public var opp2Mc:MovieClip;
      
      public var teamA_1:MovieClip;
      
      public var detailBox:MovieClip;
      
      public var opp3Mc:MovieClip;
      
      public var teamA_2:MovieClip;
      
      public var bugBtn:MovieClip;
      
      public var teamA_3:MovieClip;
      
      public var teamB_1:MovieClip;
      
      public var teamB_2:MovieClip;
      
      public var loadingShuffleMc:MovieClip;
      
      public var waitingList:MovieClip;
      
      public var teamB_3:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var selfMc:MovieClip;
      
      public var oppMc:MovieClip;
      
      public var partner2:MovieClip;
      
      public var serverMessage_mc:MovieClip;
      
      public var self3Mc:MovieClip;
      
      public function panel_privateRoom_mc_191()
      {
         addFrameScript(0,this.frame1,5,this.frame6,22,this.frame23,29,this.frame30,34,this.frame35,45,this.frame46,69,this.frame70);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent).onReadyWaitingRoom(this);
      }
      
      internal function frame23() : *
      {
         MovieClip(parent).onWaitingRoom(this);
      }
      
      internal function frame30() : *
      {
         MovieClip(parent).setUpWaitingList(this);
      }
      
      internal function frame35() : *
      {
         MovieClip(parent).onWaitingList(this);
      }
      
      internal function frame46() : *
      {
         this.gotoAndPlay("onShow");
      }
      
      internal function frame70() : *
      {
         MovieClip(parent).onCloseWaiting();
         this.gotoAndStop("idle");
      }
   }
}

