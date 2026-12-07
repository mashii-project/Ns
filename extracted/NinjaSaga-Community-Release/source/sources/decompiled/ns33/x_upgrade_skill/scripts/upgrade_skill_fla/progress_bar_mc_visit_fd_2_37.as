package upgrade_skill_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol99")]
   public dynamic class progress_bar_mc_visit_fd_2_37 extends MovieClip
   {
      
      public var timeTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var btnUnlearn:MovieClip;
      
      public var skillNameTxt:TextField;
      
      public var btnPractice:MovieClip;
      
      public var percentBar:MovieClip;
      
      public function progress_bar_mc_visit_fd_2_37()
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

