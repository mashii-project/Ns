package Halloween_battle_2016_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol78")]
   public dynamic class popup_Get_heart_ani_195 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function popup_Get_heart_ani_195()
      {
         addFrameScript(0,this.frame1,8,this.frame9,16,this.frame17,29,this.frame30);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         MovieClip(parent.parent.parent).onShowGetHeartPopup(this);
      }
      
      internal function frame17() : *
      {
         this.stop();
      }
      
      internal function frame30() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

