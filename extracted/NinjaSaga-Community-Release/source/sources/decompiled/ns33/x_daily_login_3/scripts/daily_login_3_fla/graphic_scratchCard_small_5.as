package daily_login_3_fla
{
   import flash.display.MovieClip;
   import ninjasaga.data.AppData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol99")]
   public dynamic class graphic_scratchCard_small_5 extends MovieClip
   {
      
      public function graphic_scratchCard_small_5()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,10,this.frame11);
      }
      
      internal function frame1() : *
      {
         switch(AppData.type)
         {
            case AppData.RR:
               this.gotoAndStop("rr");
               break;
            default:
               this.stop();
         }
      }
      
      internal function frame6() : *
      {
         stop();
      }
      
      internal function frame11() : *
      {
         this.stop();
      }
   }
}

