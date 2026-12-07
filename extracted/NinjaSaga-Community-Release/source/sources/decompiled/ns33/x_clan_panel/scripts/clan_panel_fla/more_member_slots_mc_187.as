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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1137")]
   public dynamic class more_member_slots_mc_187 extends MovieClip
   {
      
      public var getMoreBtn:MovieClip;
      
      public var lbl_more_slot:TextField;
      
      public var lbl_token_required:TextField;
      
      public var txt_TokenRequired:TextField;
      
      public var btn_BuyMemberSlot:MovieClip;
      
      public var lbl_your_token:TextField;
      
      public var lbl_member_slot:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var txt_MemberSlotUpgrade:TextField;
      
      public var txt_YourToken:TextField;
      
      public function more_member_slots_mc_187()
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
         MovieClip(parent.parent).onAddMemberSlot();
      }
   }
}

