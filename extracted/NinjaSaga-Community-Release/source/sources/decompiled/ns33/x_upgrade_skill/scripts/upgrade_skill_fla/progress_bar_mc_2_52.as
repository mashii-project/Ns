package upgrade_skill_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol116")]
   public dynamic class progress_bar_mc_2_52 extends MovieClip
   {
      
      public var timeTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var skillNameTxt:TextField;
      
      public var percentBar:MovieClip;
      
      public var instantLearnBtn:MovieClip;
      
      public function progress_bar_mc_2_52()
      {
         super();
         addFrameScript(0,frame1);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
   }
}

