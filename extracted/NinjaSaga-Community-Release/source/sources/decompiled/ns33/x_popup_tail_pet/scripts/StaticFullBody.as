package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol219")]
   public dynamic class StaticFullBody extends MovieClip
   {
      
      public function StaticFullBody()
      {
         addFrameScript(0,this.frame1,3,this.frame4,6,this.frame7);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame4() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         stop();
      }
   }
}

