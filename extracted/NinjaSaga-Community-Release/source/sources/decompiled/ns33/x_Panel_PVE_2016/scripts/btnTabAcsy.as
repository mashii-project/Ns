package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol11")]
   public dynamic class btnTabAcsy extends MovieClip
   {
      
      public var clickMask:MovieClip;
      
      public var btn:MovieClip;
      
      public function btnTabAcsy()
      {
         addFrameScript(0,this.frame1,6,this.frame7);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         this.stop();
      }
   }
}

