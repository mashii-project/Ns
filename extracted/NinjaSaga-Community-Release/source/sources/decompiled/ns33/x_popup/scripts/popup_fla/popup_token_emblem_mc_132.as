package popup_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol422")]
   public dynamic class popup_token_emblem_mc_132 extends MovieClip
   {
      
      public var payTokenBtn:MovieClip;
      
      public var contentTxt:TextField;
      
      public var lbl_require:TextField;
      
      public var lbl_youhave:TextField;
      
      public var tokenTxt:TextField;
      
      public var titleTxt:TextField;
      
      public var emblemTxt:TextField;
      
      public var tokenWarningTxt:TextField;
      
      public var backBtn:SimpleButton;
      
      public var getEmblemBtn:MovieClip;
      
      public var acBalanceTxt:TextField;
      
      public function popup_token_emblem_mc_132()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(this.parent).onTokenEmblemSelection();
      }
   }
}

