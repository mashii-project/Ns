package pet_shop_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol151")]
   public dynamic class btn_defenseMc_24 extends MovieClip
   {
      
      public var lbl_defensive:TextField;
      
      public function btn_defenseMc_24()
      {
         addFrameScript(0,this.frame1,5,this.frame6);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         stop();
      }
   }
}

