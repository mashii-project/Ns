package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1248")]
   public dynamic class OHDamage extends MovieClip
   {
      
      public var textMc:MovieClip;
      
      public function OHDamage()
      {
         super();
         addFrameScript(20,this.frame21);
      }
      
      internal function frame21() : *
      {
         stop();
         if(parent)
         {
            MovieClip(parent).removeChild(this);
         }
      }
   }
}

