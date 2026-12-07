package upgrade_skill_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol120")]
   public dynamic class icon_skill_counter_mc_55 extends MovieClip
   {
      
      public var timeTxt:TextField;
      
      public var clickMask:MovieClip;
      
      public function icon_skill_counter_mc_55()
      {
         super();
         addFrameScript(0,frame1);
      }
      
      internal function frame1() : *
      {
         stop();
      }
   }
}

