package Panel_80level_mission_map_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol129")]
   public dynamic class Coin_HeartBeat_Ani_44 extends MovieClip
   {
      
      public function Coin_HeartBeat_Ani_44()
      {
         addFrameScript(0,this.frame1,54,this.frame55);
         super();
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

