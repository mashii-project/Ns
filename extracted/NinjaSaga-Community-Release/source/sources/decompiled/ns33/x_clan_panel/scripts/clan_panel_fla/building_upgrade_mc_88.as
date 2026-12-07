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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol663")]
   public dynamic class building_upgrade_mc_88 extends MovieClip
   {
      
      public var curBuildingMc:MovieClip;
      
      public var nextBuildingMc:MovieClip;
      
      public var nextFunctionTxt:TextField;
      
      public var curFunctionTxt:TextField;
      
      public var goldTxt:TextField;
      
      public var lbl_temple:TextField;
      
      public var lbl_ramen:TextField;
      
      public var currencyIcon:MovieClip;
      
      public var upgradeBtn:MovieClip;
      
      public var lbl_token:TextField;
      
      public var lbl_next_level:TextField;
      
      public var nextLevelTxt:TextField;
      
      public var upgradeGoldTxt:TextField;
      
      public var curLevelTxt:TextField;
      
      public var tokenTxt:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var upgradeTokenTxt:TextField;
      
      public var lbl_cost:TextField;
      
      public var lbl_curr_level:TextField;
      
      public var lbl_hot_spring:TextField;
      
      public var lbl_training_hall:TextField;
      
      public function building_upgrade_mc_88()
      {
         addFrameScript(0,this.frame1,6,this.frame7,11,this.frame12,16,this.frame17,21,this.frame22);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         MovieClip(parent).onBuildingUpgrade();
      }
      
      internal function frame12() : *
      {
         MovieClip(parent).onBuildingUpgrade();
      }
      
      internal function frame17() : *
      {
         MovieClip(parent).onBuildingUpgrade();
      }
      
      internal function frame22() : *
      {
         MovieClip(parent).onBuildingUpgrade();
      }
   }
}

