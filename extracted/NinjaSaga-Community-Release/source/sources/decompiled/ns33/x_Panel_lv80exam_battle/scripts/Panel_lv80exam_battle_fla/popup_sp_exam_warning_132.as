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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol373")]
   public dynamic class popup_sp_exam_warning_132 extends MovieClip
   {
      
      public var displayTxt:TextField;
      
      public var btnContinue:MovieClip;
      
      public var btnGo:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var titleTxt:TextField;
      
      public var btnConfirm:MovieClip;
      
      public function popup_sp_exam_warning_132()
      {
         addFrameScript(0,this.frame1,5,this.frame6);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent.parent).onShowNotice();
         stop();
      }
   }
}

