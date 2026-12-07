package upgrade_skill_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol291")]
   public dynamic class skill_upgrade_mc_96 extends MovieClip
   {
      
      public var percentIcon:MovieClip;
      
      public var learnBtn:MovieClip;
      
      public var percentBar:MovieClip;
      
      public var lvTxt:TextField;
      
      public var maxTxt:TextField;
      
      public var Icon:MovieClip;
      
      public function skill_upgrade_mc_96()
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

