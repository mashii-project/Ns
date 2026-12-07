package arena_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol383")]
   public dynamic class arrow_140 extends MovieClip
   {
      
      public function arrow_140()
      {
         addFrameScript(0,this.frame1,18,this.frame19);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame19() : *
      {
         this.gotoAndPlay("Upgrade");
      }
   }
}

