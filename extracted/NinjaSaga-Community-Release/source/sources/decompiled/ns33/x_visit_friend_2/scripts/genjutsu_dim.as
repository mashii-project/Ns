package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol21")]
   public dynamic class genjutsu_dim extends MovieClip
   {
      
      public function genjutsu_dim()
      {
         addFrameScript(0,this.frame1);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
   }
}

