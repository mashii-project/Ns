package popup_reset_skill_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol288")]
   public dynamic class reset_price_mccopy_109 extends MovieClip
   {
      
      public var userTxt2:TextField;
      
      public var userTxt1:TextField;
      
      public var emblemuserMc:MovieClip;
      
      public var emblemBtn:SimpleButton;
      
      public var emblemBtn2:MovieClip;
      
      public var freeuserMc:MovieClip;
      
      public var btnResetSkill:MovieClip;
      
      public function reset_price_mccopy_109()
      {
         addFrameScript(1,this.frame2,6,this.frame7);
         super();
      }
      
      internal function frame2() : *
      {
         MovieClip(parent.parent).onFreeUser();
         stop();
      }
      
      internal function frame7() : *
      {
         MovieClip(parent.parent).onPremiumUser();
         stop();
      }
   }
}

