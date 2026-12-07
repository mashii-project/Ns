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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol845")]
   public dynamic class tournament_mc_127 extends MovieClip
   {
      
      public var clanTokenTitle:TextField;
      
      public var noClanMc:MovieClip;
      
      public var confirmBtn:MovieClip;
      
      public var tournamentTitle:TextField;
      
      public var reqTokenTitle:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var reqTokenTxt:TextField;
      
      public var formulaTxt:TextField;
      
      public var clanTokenTxt:TextField;
      
      public function tournament_mc_127()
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
         MovieClip(parent).onTournament();
      }
   }
}

