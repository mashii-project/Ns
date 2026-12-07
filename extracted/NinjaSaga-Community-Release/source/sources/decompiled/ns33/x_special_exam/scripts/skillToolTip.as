package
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol49")]
   public dynamic class skillToolTip extends MovieClip
   {
      
      public var cooldownTxt:TextField;
      
      public var currskillTxt:TextField;
      
      public var skillNameTxt:TextField;
      
      public var iconMC:MovieClip;
      
      public var classMC:MovieClip;
      
      public var healTxt:TextField;
      
      public var healIcon:MovieClip;
      
      public var iconCooldown:MovieClip;
      
      public var damageIcon:MovieClip;
      
      public function skillToolTip()
      {
         addFrameScript(1,this.frame2);
         super();
      }
      
      internal function frame2() : *
      {
         this.stop();
         MovieClip(parent.parent.parent.parent).initClassBtnInfo(this);
      }
   }
}

