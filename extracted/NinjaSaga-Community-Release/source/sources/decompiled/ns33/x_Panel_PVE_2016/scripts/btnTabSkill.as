package
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol41")]
   public dynamic class btnTabSkill extends MovieClip
   {
      
      public var icon:MovieClip;
      
      public var clickMask:MovieClip;
      
      public var btn:SimpleButton;
      
      public function btnTabSkill()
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

