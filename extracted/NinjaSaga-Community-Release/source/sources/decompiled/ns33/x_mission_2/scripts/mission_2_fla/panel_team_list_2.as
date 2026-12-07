package mission_2_fla
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol168")]
   public dynamic class panel_team_list_2 extends MovieClip
   {
      
      public var recruit2:MovieClip;
      
      public var recruit1:MovieClip;
      
      public var recruit0:MovieClip;
      
      public var title:TextField;
      
      public function panel_team_list_2()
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

