package requestBox_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol181")]
   public dynamic class panel_requestBox_mc_2 extends MovieClip
   {
      
      public var pageTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var btnNextPage:SimpleButton;
      
      public var btnClose:SimpleButton;
      
      public var btnClearAll:MovieClip;
      
      public var row0:MovieClip;
      
      public var row1:MovieClip;
      
      public var tag0:MovieClip;
      
      public var row2:MovieClip;
      
      public var tag1:MovieClip;
      
      public var row3:MovieClip;
      
      public var dspTxt:TextField;
      
      public var popupRewardMc:MovieClip;
      
      public var titleTxt:TextField;
      
      public var row4:MovieClip;
      
      public var btnGetAll:MovieClip;
      
      public function panel_requestBox_mc_2()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         stop();
         MovieClip(this.parent.parent).onInitNoFriendPanel(this);
      }
   }
}

