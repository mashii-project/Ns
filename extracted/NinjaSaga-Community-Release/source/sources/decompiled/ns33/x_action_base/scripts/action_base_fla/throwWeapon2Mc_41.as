package action_base_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol68")]
   public dynamic class throwWeapon2Mc_41 extends MovieClip
   {
      
      public function throwWeapon2Mc_41()
      {
         super();
         addFrameScript(0,frame1,15,frame16);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         gotoAndStop(1);
      }
   }
}

