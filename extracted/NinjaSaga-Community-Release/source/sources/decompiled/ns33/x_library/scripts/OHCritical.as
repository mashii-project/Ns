package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1252")]
   public dynamic class OHCritical extends MovieClip
   {
      
      public var textMc:MovieClip;
      
      public function OHCritical()
      {
         super();
         addFrameScript(40,this.frame41);
      }
      
      internal function frame41() : *
      {
         stop();
         if(parent)
         {
            MovieClip(parent).removeChild(this);
         }
      }
   }
}

