package arena_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol123")]
   public dynamic class loading_wheel_and_bg_10 extends MovieClip
   {
      
      public var loading:MovieClip;
      
      public function loading_wheel_and_bg_10()
      {
         addFrameScript(0,this.frame1,1,this.frame2);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame2() : *
      {
         this.stop();
      }
   }
}

