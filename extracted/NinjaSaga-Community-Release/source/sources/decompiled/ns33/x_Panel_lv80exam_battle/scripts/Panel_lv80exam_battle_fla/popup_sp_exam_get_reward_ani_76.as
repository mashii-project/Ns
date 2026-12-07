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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol365")]
   public dynamic class popup_sp_exam_get_reward_ani_76 extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      public function popup_sp_exam_get_reward_ani_76()
      {
         addFrameScript(0,this.frame1,6,this.frame7,8,this.frame9,18,this.frame19,38,this.frame39,39,this.frame40);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame7() : *
      {
         MovieClip(parent.parent).initRewardList();
      }
      
      internal function frame9() : *
      {
         this.stop();
      }
      
      internal function frame19() : *
      {
         this.stop();
      }
      
      internal function frame39() : *
      {
         this.onExit();
      }
      
      internal function frame40() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

