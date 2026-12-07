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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol905")]
   public dynamic class panel_clan_battle_130 extends MovieClip
   {
      
      public var member_3:MovieClip;
      
      public var lbl_clan_fight:TextField;
      
      public var member_1:MovieClip;
      
      public var lbl_recruit_name:TextField;
      
      public var pageTxt:TextField;
      
      public var lbl_member:TextField;
      
      public var lbl_name:TextField;
      
      public var backPageBtn:MovieClip;
      
      public var lbl_recruit:TextField;
      
      public var searchBtn:MovieClip;
      
      public var searchTxt:TextField;
      
      public var clan_1:MovieClip;
      
      public var clan_2:MovieClip;
      
      public var member_10:MovieClip;
      
      public var clan_3:MovieClip;
      
      public var lbl_id:TextField;
      
      public var fightBtn:MovieClip;
      
      public var lbl_recruited:TextField;
      
      public var clan_4:MovieClip;
      
      public var nextPageBtn:SimpleButton;
      
      public var lbl_recruit_message:TextField;
      
      public var clan_5:MovieClip;
      
      public var member_8:MovieClip;
      
      public var clan_6:MovieClip;
      
      public var member_9:MovieClip;
      
      public var clan_7:MovieClip;
      
      public var totalTxt:TextField;
      
      public var lbl_recruit_stamina:TextField;
      
      public var txt_memberRecruited:TextField;
      
      public var clan_8:MovieClip;
      
      public var member_6:MovieClip;
      
      public var closeBtn:SimpleButton;
      
      public var clan_9:MovieClip;
      
      public var member_7:MovieClip;
      
      public var member_4:MovieClip;
      
      public var lbl_clan_battle:TextField;
      
      public var lbl_master:TextField;
      
      public var member_5:MovieClip;
      
      public var lbl_recruit_reputation:TextField;
      
      public var lbl_recruit_level:TextField;
      
      public var backBtn:MovieClip;
      
      public var member_2:MovieClip;
      
      public var lbl_reputation:TextField;
      
      public var prevPageBtn:SimpleButton;
      
      public function panel_clan_battle_130()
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
         MovieClip(parent).onBattleMemberList();
      }
   }
}

