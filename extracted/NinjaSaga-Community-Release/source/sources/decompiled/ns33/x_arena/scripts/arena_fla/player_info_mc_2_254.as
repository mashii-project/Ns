package arena_fla
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol686")]
   public dynamic class player_info_mc_2_254 extends MovieClip
   {
      
      public var emblemIcon:MovieClip;
      
      public var rankIcon:MovieClip;
      
      public var pushTeamB:SimpleButton;
      
      public var pushTeamA:SimpleButton;
      
      public var skillBtn1:MovieClip;
      
      public var skillBtn3:MovieClip;
      
      public var holder:MovieClip;
      
      public var skillBtn2:MovieClip;
      
      public var charLevelMC:MovieClip;
      
      public var char_name:TextField;
      
      public function player_info_mc_2_254()
      {
         addFrameScript(0,this.frame1);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

