package
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol980")]
   public dynamic class XpDisplay extends MovieClip
   {
      
      public var txt:TextField;
      
      public function XpDisplay()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

