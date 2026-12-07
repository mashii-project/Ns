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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol395")]
   public dynamic class popup_mission_complete_new_115 extends MovieClip
   {
      
      public var tpTxt:TextField;
      
      public var feedBase:MovieClip;
      
      public var rewardHolder:MovieClip;
      
      public var shareBtn:MovieClip;
      
      public var sp:MovieClip;
      
      public var tp:MovieClip;
      
      public var goldTxt:TextField;
      
      public var okBtn:SimpleButton;
      
      public var forumBanner:MovieClip;
      
      public var doubleXPMc:MovieClip;
      
      public var weaponHolder:MovieClip;
      
      public var xpTxt:TextField;
      
      public var skipBtn:MovieClip;
      
      public var iconHolder:MovieClip;
      
      public var feedCaptionTxt:TextField;
      
      public var feedStar:MovieClip;
      
      public var nameTxt:TextField;
      
      public var feedTitleTxt:TextField;
      
      public var lbl_success_title:TextField;
      
      public function popup_mission_complete_new_115()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,32,this.frame33,42,this.frame43);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(this.parent).readyMissionComplete();
      }
      
      internal function frame33() : *
      {
         MovieClip(this.parent).onshowmissiontitle();
      }
      
      internal function frame43() : *
      {
         MovieClip(this.parent).onMissionComplete();
      }
   }
}

