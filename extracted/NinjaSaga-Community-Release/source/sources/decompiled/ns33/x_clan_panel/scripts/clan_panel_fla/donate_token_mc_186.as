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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1108")]
   public dynamic class donate_token_mc_186 extends MovieClip
   {
      
      public var lbl_gold_to_donate:TextField;
      
      public var goldTxt:TextField;
      
      public var donateBtn:MovieClip;
      
      public var lbl_donate_gold:TextField;
      
      public var clanGoldTxt:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var lbl_clan_gold:TextField;
      
      public var donateGoldTxt:TextField;
      
      public var lbl_your_gold:TextField;
      
      public function donate_token_mc_186()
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
         MovieClip(parent.parent).onDonateToken();
      }
   }
}

