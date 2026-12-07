package shop_new_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol329")]
   public dynamic class Coin_HeartBeat_Ani_128 extends MovieClip
   {
      
      public function Coin_HeartBeat_Ani_128()
      {
         super();
         addFrameScript(0,this.frame1,54,this.frame55);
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

