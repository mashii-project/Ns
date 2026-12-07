package upgrade_skill_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.media.*;
   import flash.net.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.system.*;
   import flash.text.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol303")]
   public dynamic class popup_skill_preview_ani_102 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_skill_preview_ani_102()
      {
         super();
         addFrameScript(0,frame1,11,frame12,24,frame25,28,frame29);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame12() : *
      {
         MovieClip(parent.parent).onView(this);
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

