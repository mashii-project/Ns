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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol727")]
   public dynamic class stamina_panel_100 extends MovieClip
   {
      
      public var lbl_title_increasemaxsta_cost:TextField;
      
      public var lbl_title_max:TextField;
      
      public var staRollMc:MovieClip;
      
      public var lbl_title_restoresta:TextField;
      
      public var txt_upgrade_maxsta_description:TextField;
      
      public var txt_restore_sta_description:TextField;
      
      public var lbl_title_restoresta_cost:TextField;
      
      public var lbl_title_buystamina:TextField;
      
      public var txt_maxsta_cur:TextField;
      
      public var txt_stamina_cur:TextField;
      
      public var staRollTxt:TextField;
      
      public var txt_restore_sta_roll:TextField;
      
      public var txt_upgrade_maxsta_cost:TextField;
      
      public var staminaBar:MovieClip;
      
      public var btn_upgrade:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var lbl_title_increasemaxsta:TextField;
      
      public var txt_restore_sta_cost:TextField;
      
      public var txt_maxsta_upgradeto:TextField;
      
      public var tokenMc:MovieClip;
      
      public var btn_restore:MovieClip;
      
      public var lbl_title_max_upgradeto:TextField;
      
      public var staRollIconMc:MovieClip;
      
      public function stamina_panel_100()
      {
         addFrameScript(0,this.frame1,1,this.frame2);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame2() : *
      {
         this.stop();
         MovieClip(parent).onShowBuyStamina();
      }
   }
}

