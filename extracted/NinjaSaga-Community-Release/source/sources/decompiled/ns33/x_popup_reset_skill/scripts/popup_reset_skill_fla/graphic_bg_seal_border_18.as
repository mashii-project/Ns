package popup_reset_skill_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol206")]
   public dynamic class graphic_bg_seal_border_18 extends MovieClip
   {
      
      public var talent:MovieClip;
      
      public var btnLearnSkill1:MovieClip;
      
      public var senjutsu:MovieClip;
      
      public var secret:MovieClip;
      
      public var btnLearnSkill2:MovieClip;
      
      public var btnLearnSkill3:MovieClip;
      
      public function graphic_bg_seal_border_18()
      {
         addFrameScript(5,this.frame6,11,this.frame12,15,this.frame16,21,this.frame22);
         super();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent.parent.parent).updateSkillTypeIcon(this);
         stop();
      }
      
      internal function frame12() : *
      {
         MovieClip(parent.parent.parent).updateTalentTypeIcon(this);
         stop();
      }
      
      internal function frame16() : *
      {
         MovieClip(parent.parent.parent).updateTalentTypeIcon(this);
         stop();
      }
      
      internal function frame22() : *
      {
         MovieClip(parent.parent.parent).updateSenjutsuTypeIcon(this);
         stop();
      }
   }
}

