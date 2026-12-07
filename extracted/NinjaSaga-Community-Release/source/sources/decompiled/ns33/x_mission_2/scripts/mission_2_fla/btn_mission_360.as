package mission_2_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol847")]
   public dynamic class btn_mission_360 extends MovieClip
   {
      
      public var tpTxt:TextField;
      
      public var sp:MovieClip;
      
      public var tp:MovieClip;
      
      public var goldTxt:TextField;
      
      public var lockMc:MovieClip;
      
      public var doubleXPMc:MovieClip;
      
      public var levelTxt:TextField;
      
      public var xpTxt:TextField;
      
      public var nameTxt:TextField;
      
      public function btn_mission_360()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,10,this.frame11);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
      }
      
      internal function frame11() : *
      {
         this.stop();
      }
   }
}

