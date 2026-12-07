package popup_Mission_Reward_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol26")]
   public dynamic class icon_8 extends MovieClip
   {
      
      public var rewardIcon:MovieClip;
      
      public var skillIcon:MovieClip;
      
      public var amountTxt:TextField;
      
      public function icon_8()
      {
         addFrameScript(0,this.frame1,1,this.frame2);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
   }
}

