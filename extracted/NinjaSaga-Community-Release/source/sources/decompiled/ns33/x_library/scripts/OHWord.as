package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1240")]
   public dynamic class OHWord extends MovieClip
   {
      
      public var textMc:MovieClip;
      
      public function OHWord()
      {
         super();
         addFrameScript(18,this.frame19);
      }
      
      internal function frame19() : *
      {
         stop();
         if(parent)
         {
            MovieClip(parent).removeChild(this);
         }
      }
   }
}

