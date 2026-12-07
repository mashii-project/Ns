package _3rd_ann_menu_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol53")]
   public dynamic class popup_prizelist_3rd_ann_ani_54 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public function popup_prizelist_3rd_ann_ani_54()
      {
         addFrameScript(0,this.frame1,8,this.frame9,14,this.frame15,28,this.frame29);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent.parent.parent).onShowPrizeList(this);
      }
      
      internal function frame15() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

