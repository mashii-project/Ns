package
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol31")]
   public dynamic class XpDisplay extends MovieClip
   {
      
      public var txt:TextField;
      
      public function XpDisplay()
      {
         addFrameScript(0,this.frame1);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

