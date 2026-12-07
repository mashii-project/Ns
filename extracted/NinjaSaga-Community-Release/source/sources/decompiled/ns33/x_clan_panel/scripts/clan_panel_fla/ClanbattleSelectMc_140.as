package clan_panel_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol936")]
   public dynamic class ClanbattleSelectMc_140 extends MovieClip
   {
      
      public var lbl_control:TextField;
      
      public var quickBtn:MovieClip;
      
      public var btn_backtoRecruitmember:MovieClip;
      
      public var manualBtn:MovieClip;
      
      public var txt_MemberName2:TextField;
      
      public var lbl_system:TextField;
      
      public var lbl_battle_select:TextField;
      
      public var txt_MemberName1:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var txt_OpponentClanName:TextField;
      
      public function ClanbattleSelectMc_140()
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
         MovieClip(parent).onBattleSelect();
      }
   }
}

