package pet_shop_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol145")]
   public dynamic class btn_attackMc_21 extends MovieClip
   {
      
      public var lbl_offensive:TextField;
      
      public function btn_attackMc_21()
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

