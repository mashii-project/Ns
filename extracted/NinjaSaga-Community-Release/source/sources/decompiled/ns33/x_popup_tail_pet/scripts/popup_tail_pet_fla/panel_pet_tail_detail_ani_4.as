package popup_tail_pet_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol665")]
   public dynamic class panel_pet_tail_detail_ani_4 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public var prevBtn:SimpleButton;
      
      public var nextBtn:SimpleButton;
      
      public function panel_pet_tail_detail_ani_4()
      {
         addFrameScript(0,this.frame1,4,this.frame5,13,this.frame14,20,this.frame21,26,this.frame27,33,this.frame34);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent).updateDetail();
         stop();
      }
      
      internal function frame14() : *
      {
         MovieClip(parent.parent).updateDetail();
      }
      
      internal function frame21() : *
      {
         this.stop();
      }
      
      internal function frame27() : *
      {
         MovieClip(parent.parent).updateDetail();
      }
      
      internal function frame34() : *
      {
         this.stop();
      }
   }
}

