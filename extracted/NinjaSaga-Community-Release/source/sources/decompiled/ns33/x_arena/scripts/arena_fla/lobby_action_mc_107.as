package arena_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol365")]
   public dynamic class lobby_action_mc_107 extends MovieClip
   {
      
      public var messageText:TextField;
      
      public var dateTxt:TextField;
      
      public var btnTournamentMc:MovieClip;
      
      public var btnJoinRoomMc:MovieClip;
      
      public var btnOpenRoomMc:MovieClip;
      
      public var emblemField:MovieClip;
      
      public var btnCancel:MovieClip;
      
      public var btnQuickMatch:MovieClip;
      
      public function lobby_action_mc_107()
      {
         addFrameScript(0,this.frame1,3,this.frame4);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame4() : *
      {
         stop();
      }
   }
}

