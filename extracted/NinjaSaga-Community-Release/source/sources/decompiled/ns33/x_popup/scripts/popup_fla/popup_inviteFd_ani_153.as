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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol473")]
   public dynamic class popup_inviteFd_ani_153 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_inviteFd_ani_153()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,9,this.frame10,24,this.frame25,28,this.frame29);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
      }
      
      internal function frame10() : *
      {
         MovieClip(parent).onShowInviteFriend();
         this.stop();
      }
      
      internal function frame25() : *
      {
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

