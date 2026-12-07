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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1098")]
   public dynamic class donate_token_mc_179 extends MovieClip
   {
      
      public var lbl_changeTxt:TextField;
      
      public var lbl_changeNameWarn:TextField;
      
      public var currencyIcon:MovieClip;
      
      public var tokenTxt:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var changeBtn:MovieClip;
      
      public var changeNameTxt:TextField;
      
      public function donate_token_mc_179()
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
         MovieClip(parent.parent).onChangeName();
         stop();
      }
   }
}

