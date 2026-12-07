package
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol17")]
   public dynamic class btnTabBack extends MovieClip
   {
      
      public var icon:MovieClip;
      
      public var clickMask:MovieClip;
      
      public var btn:SimpleButton;
      
      public function btnTabBack()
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

