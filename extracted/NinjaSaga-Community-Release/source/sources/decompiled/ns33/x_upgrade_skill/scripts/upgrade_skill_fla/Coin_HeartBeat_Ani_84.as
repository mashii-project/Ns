package upgrade_skill_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol249")]
   public dynamic class Coin_HeartBeat_Ani_84 extends MovieClip
   {
      
      public function Coin_HeartBeat_Ani_84()
      {
         super();
         addFrameScript(0,frame1,54,frame55);
      }
      
      internal function frame1() : *
      {
         this.play();
      }
      
      internal function frame55() : *
      {
         this.gotoAndPlay(1);
      }
   }
}

