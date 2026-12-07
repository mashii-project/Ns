package upgrade_skill_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol121")]
   public dynamic class skill_timer_mc_51 extends MovieClip
   {
      
      public var iconMC:MovieClip;
      
      public var barMC:MovieClip;
      
      public function skill_timer_mc_51()
      {
         super();
         addFrameScript(0,frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

