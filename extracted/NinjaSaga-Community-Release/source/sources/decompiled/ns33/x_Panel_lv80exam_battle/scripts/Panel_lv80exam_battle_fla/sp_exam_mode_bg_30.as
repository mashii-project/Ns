package Panel_lv80exam_battle_fla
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
   public dynamic class sp_exam_mode_bg_30 extends MovieClip
   {
      
      public var dateTxt:TextField;
      
      public var tabMC:MovieClip;
      
      public var titleTxt:TextField;
      
      public function sp_exam_mode_bg_30()
      {
         addFrameScript(0,this.frame1,4,this.frame5,8,this.frame9,12,this.frame13);
         super();
      }
      
      internal function frame1() : *
      {
         MovieClip(parent.parent.parent).initHardModeTab(this);
         stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent.parent).initEasyModeTab(this);
         stop();
      }
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame13() : *
      {
         stop();
      }
   }
}

