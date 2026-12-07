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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol208")]
   public dynamic class panel_bg_seal_border_16 extends MovieClip
   {
      
      public var resetTypeIcon:MovieClip;
      
      public function panel_bg_seal_border_16()
      {
         addFrameScript(0,this.frame1,5,this.frame6,16,this.frame17,24,this.frame25,32,this.frame33,40,this.frame41);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent.parent).updateResetType(this);
         stop();
      }
      
      internal function frame17() : *
      {
         MovieClip(parent.parent).updateResetType(this);
      }
      
      internal function frame25() : *
      {
         this.stop();
      }
      
      internal function frame33() : *
      {
         MovieClip(parent.parent).updateResetType(this);
      }
      
      internal function frame41() : *
      {
         this.stop();
      }
   }
}

