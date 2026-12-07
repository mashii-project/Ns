package
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol114")]
   public dynamic class StoryMC_2 extends MovieClip
   {
      
      public var btnWind:SimpleButton;
      
      public var btnEarth:SimpleButton;
      
      public var btnWater:SimpleButton;
      
      public var btnFire:SimpleButton;
      
      public var lbl_school_desc:TextField;
      
      public var btnLightning:SimpleButton;
      
      public var dialogueTxt:TextField;
      
      public function StoryMC_2()
      {
         super();
         addFrameScript(0,this.frame1);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
   }
}

