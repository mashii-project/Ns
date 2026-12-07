package Popup_Password_2014_fla
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol64")]
   public dynamic class popup_you_win_mc_7 extends MovieClip
   {
      
      public var btnContinue:SimpleButton;
      
      public var lbl_createcharacter:TextField;
      
      public var btnLeave:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var panel:MovieClip;
      
      public var btnSignUp:MovieClip;
      
      public function popup_you_win_mc_7()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame2() : *
      {
         this.stop();
      }
   }
}

