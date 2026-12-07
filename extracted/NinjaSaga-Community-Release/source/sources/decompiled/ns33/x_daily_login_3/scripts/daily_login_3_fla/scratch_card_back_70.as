package daily_login_3_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol284")]
   public dynamic class scratch_card_back_70 extends MovieClip
   {
      
      public var tpTxt:TextField;
      
      public var tpMc:MovieClip;
      
      public var dateTxt:TextField;
      
      public var worldHistoryBtn:MovieClip;
      
      public var btnHelp:SimpleButton;
      
      public var skillTxt:TextField;
      
      public var grandPrizeTxt:TextField;
      
      public var goldTxt:TextField;
      
      public var xpMc:MovieClip;
      
      public var skillMc:MovieClip;
      
      public var backTxt:TextField;
      
      public var itemMc:MovieClip;
      
      public var reward_2:MovieClip;
      
      public var itemTxt:TextField;
      
      public var lbl_loginnotice2:TextField;
      
      public var reward:MovieClip;
      
      public var reward_1:MovieClip;
      
      public var tokenTxt:TextField;
      
      public var backMc:MovieClip;
      
      public var reward_0:MovieClip;
      
      public var xpTxt:TextField;
      
      public var weaponTxt:TextField;
      
      public var weaponMc:MovieClip;
      
      public var goldMc:MovieClip;
      
      public var helpMc:MovieClip;
      
      public var tokenMc:MovieClip;
      
      public var scatchNowBtn:MovieClip;
      
      public function scratch_card_back_70()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,10,this.frame11);
      }
      
      internal function frame1() : *
      {
         MovieClip(parent.parent.parent).onInitRewardListFB(this);
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent.parent.parent).onInitRewardListRR(this);
         stop();
      }
      
      internal function frame11() : *
      {
         MovieClip(parent.parent.parent).onInitRewardListRR(this);
         this.stop();
      }
   }
}

