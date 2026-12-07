package mission_2_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol866")]
   public dynamic class panel_mission_list_117 extends MovieClip
   {
      
      public var doubleXPTxt:MovieClip;
      
      public var arrowMc1:MovieClip;
      
      public var arrowMc:MovieClip;
      
      public var rollMC:MovieClip;
      
      public var menu1:MovieClip;
      
      public var btnEightyPrevPage:SimpleButton;
      
      public var menu2:MovieClip;
      
      public var story:MovieClip;
      
      public var doubleXPMc:MovieClip;
      
      public var detailMc:MovieClip;
      
      public var txt_misssionselect:TextField;
      
      public var btnExit:SimpleButton;
      
      public var missionListMc:MovieClip;
      
      public var specialQuestIcon:MovieClip;
      
      public var gradeSList:MovieClip;
      
      public var specialQuestTabIcon:MovieClip;
      
      public var other:MovieClip;
      
      public var btnEightyNextPage:SimpleButton;
      
      public var backBtn:SimpleButton;
      
      public function panel_mission_list_117()
      {
         super();
         addFrameScript(0,this.frame1,20,this.frame21,24,this.frame25,26,this.frame27,32,this.frame33,37,this.frame38);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame21() : *
      {
         this.stop();
         MovieClip(parent).onGradeList();
      }
      
      internal function frame25() : *
      {
         this.stop();
      }
      
      internal function frame27() : *
      {
         MovieClip(parent).initList(this);
      }
      
      internal function frame33() : *
      {
         this.stop();
         MovieClip(parent).onMissionList();
      }
      
      internal function frame38() : *
      {
         this.stop();
         MovieClip(parent).onDetail();
      }
   }
}

