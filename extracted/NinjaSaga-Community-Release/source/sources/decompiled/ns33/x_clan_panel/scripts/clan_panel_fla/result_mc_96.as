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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol687")]
   public dynamic class result_mc_96 extends MovieClip
   {
      
      public var lbl_win:TextField;
      
      public var loseClanTxt:TextField;
      
      public var SelfWinRepTxt:TextField;
      
      public var loseTotalRepTxt:TextField;
      
      public var winTotalRepTxt:TextField;
      
      public var loseRepTxt:TextField;
      
      public var okBtn:SimpleButton;
      
      public var bgHolder:MovieClip;
      
      public var lbl_lose_repu:TextField;
      
      public var winRepTxt:TextField;
      
      public var lbl_lose:TextField;
      
      public var winClanTxt:TextField;
      
      public var lbl_win_repu:TextField;
      
      public var lbl_battle_result:TextField;
      
      public var selfLoseRepTxt:TextField;
      
      public function result_mc_96()
      {
         addFrameScript(0,this.frame1,5,this.frame6);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         MovieClip(parent).onBattleResult();
      }
   }
}

