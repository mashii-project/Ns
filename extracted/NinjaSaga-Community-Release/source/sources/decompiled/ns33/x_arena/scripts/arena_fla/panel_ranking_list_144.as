package arena_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol456")]
   public dynamic class panel_ranking_list_144 extends MovieClip
   {
      
      public var myRanking:TextField;
      
      public var pvp_8:MovieClip;
      
      public var pvp_9:MovieClip;
      
      public var buttonClose:SimpleButton;
      
      public var pageTxt:TextField;
      
      public var lbl_member:TextField;
      
      public var searchBtn:MovieClip;
      
      public var labelLevel:TextField;
      
      public var buttonNextPage:SimpleButton;
      
      public var gold_tooltip:MovieClip;
      
      public var searchTxt:TextField;
      
      public var labelPvpPoint:TextField;
      
      public var pvp_10:MovieClip;
      
      public var buttonRankingListTournament:MovieClip;
      
      public var btn_sendrequest:MovieClip;
      
      public var labelRanking:TextField;
      
      public var pvp_1:MovieClip;
      
      public var pvp_point_box:MovieClip;
      
      public var pvp_2:MovieClip;
      
      public var pvp_3:MovieClip;
      
      public var labelId:TextField;
      
      public var labelName:TextField;
      
      public var pvp_4:MovieClip;
      
      public var labelTitle:TextField;
      
      public var pvp_5:MovieClip;
      
      public var backBtn:MovieClip;
      
      public var pvp_6:MovieClip;
      
      public var labelRemark:TextField;
      
      public var myRankingTitle:TextField;
      
      public var pvp_7:MovieClip;
      
      public var buttonPreviousPage:SimpleButton;
      
      public function panel_ranking_list_144()
      {
         addFrameScript(0,this.frame1,4,this.frame5);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent).onRankingList();
      }
   }
}

