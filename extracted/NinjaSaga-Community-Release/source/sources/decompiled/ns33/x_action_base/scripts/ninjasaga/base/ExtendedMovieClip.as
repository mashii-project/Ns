package ninjasaga.base
{
   import flash.display.MovieClip;
   import flash.utils.getDefinitionByName;
   
   public class ExtendedMovieClip extends MovieClip
   {
      
      public function ExtendedMovieClip()
      {
         super();
      }
      
      public function getAsset(param1:String) : MovieClip
      {
         var _loc2_:Class = Class(getDefinitionByName(param1));
         return new _loc2_();
      }
   }
}

