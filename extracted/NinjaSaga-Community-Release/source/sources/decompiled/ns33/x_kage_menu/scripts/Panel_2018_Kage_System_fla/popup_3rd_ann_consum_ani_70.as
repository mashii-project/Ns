package Panel_2018_Kage_System_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol303")]
   public dynamic class popup_3rd_ann_consum_ani_70 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public var panelMC:MovieClip;
      
      public function popup_3rd_ann_consum_ani_70()
      {
         addFrameScript(0,this.frame1,18,this.frame19,24,this.frame25,49,this.frame50,50,this.frame51);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame19() : *
      {
         MovieClip(parent.parent.parent).onShowPopup(this);
      }
      
      internal function frame25() : *
      {
         this.stop();
      }
      
      internal function frame50() : *
      {
         MovieClip(parent).onExit();
      }
      
      internal function frame51() : *
      {
         gotoAndStop("idle");
      }
   }
}

