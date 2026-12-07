package pet_shop_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol154")]
   public dynamic class btn_AllMc_25 extends MovieClip
   {
      
      public var lbl_all:TextField;
      
      public function btn_AllMc_25()
      {
         addFrameScript(0,this.frame1,5,this.frame6);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
      }
   }
}

