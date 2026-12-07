package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol88")]
   public dynamic class water_tab extends MovieClip
   {
      
      public function water_tab()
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

