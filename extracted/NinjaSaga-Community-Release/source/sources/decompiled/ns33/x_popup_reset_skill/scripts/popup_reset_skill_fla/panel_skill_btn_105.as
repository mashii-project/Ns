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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol232")]
   public dynamic class panel_skill_btn_105 extends MovieClip
   {
      
      public var skill_1:MovieClip;
      
      public var arrow1:MovieClip;
      
      public var skill_2:MovieClip;
      
      public var arrow2:MovieClip;
      
      public var skill_3:MovieClip;
      
      public var arrow3:MovieClip;
      
      public function panel_skill_btn_105()
      {
         addFrameScript(0,this.frame1,6,this.frame7);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         MovieClip(parent.parent).updateTalentTypeIconMC(this);
         this.stop();
      }
   }
}

