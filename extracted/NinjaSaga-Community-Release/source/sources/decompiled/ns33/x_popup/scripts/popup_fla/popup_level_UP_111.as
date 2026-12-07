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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol361")]
   public dynamic class popup_level_UP_111 extends MovieClip
   {
      
      public var lbl_nextlevel:TextField;
      
      public var cpTxt:TextField;
      
      public var okBtn:SimpleButton;
      
      public var lvTxt:TextField;
      
      public var lbl_levelup_title:TextField;
      
      public var xpTxt:TextField;
      
      public var hpTxt:TextField;
      
      public var agiTxt:TextField;
      
      public function popup_level_UP_111()
      {
         super();
         addFrameScript(0,this.frame1,38,this.frame39,61,this.frame62,77,this.frame78,99,this.frame100,122,this.frame123,131,this.frame132,139,this.frame140);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame39() : *
      {
         MovieClip(this.parent).onshowLevelUptitle();
      }
      
      internal function frame62() : *
      {
         MovieClip(this.parent).showLevelUpText("lv");
      }
      
      internal function frame78() : *
      {
         MovieClip(this.parent).showLevelUpText("hp");
      }
      
      internal function frame100() : *
      {
         MovieClip(this.parent).showLevelUpText("cp");
      }
      
      internal function frame123() : *
      {
         MovieClip(this.parent).showLevelUpText("agi");
      }
      
      internal function frame132() : *
      {
         MovieClip(this.parent).showLevelUpText("xp");
      }
      
      internal function frame140() : *
      {
         this.stop();
         MovieClip(this.parent).onShowLevelUpFinish();
      }
   }
}

