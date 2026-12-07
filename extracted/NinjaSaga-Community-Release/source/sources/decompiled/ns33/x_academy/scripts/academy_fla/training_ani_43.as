package academy_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol181")]
   public dynamic class training_ani_43 extends MovieClip
   {
      
      public function training_ani_43()
      {
         super();
         addFrameScript(0,frame1,14,frame15);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame15() : *
      {
         this.gotoAndPlay("show");
      }
   }
}

