package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1245")]
   public dynamic class OHHeal extends MovieClip
   {
      
      public var textMc:MovieClip;
      
      public function OHHeal()
      {
         super();
         addFrameScript(33,this.frame34);
      }
      
      internal function frame34() : *
      {
         stop();
         if(parent)
         {
            MovieClip(parent).removeChild(this);
         }
      }
   }
}

