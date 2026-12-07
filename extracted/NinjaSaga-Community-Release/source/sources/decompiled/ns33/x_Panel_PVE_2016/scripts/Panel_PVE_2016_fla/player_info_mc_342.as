package Panel_PVE_2016_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol255")]
   public dynamic class player_info_mc_342 extends MovieClip
   {
      
      public var emblemIcon:MovieClip;
      
      public var rankIcon:MovieClip;
      
      public var skillBtn1:MovieClip;
      
      public var skillBtn3:MovieClip;
      
      public var skillBtn2:MovieClip;
      
      public var charLevelMC:MovieClip;
      
      public var char_name:TextField;
      
      public var kickBtn:MovieClip;
      
      public function player_info_mc_342()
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

