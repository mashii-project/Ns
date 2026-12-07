package material_house_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol149")]
   public dynamic class sbg_forge_light_ani_68 extends MovieClip
   {
      
      public function sbg_forge_light_ani_68()
      {
         addFrameScript(0,this.frame1,31,this.frame32);
         super();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame32() : *
      {
         this.gotoAndPlay("light");
      }
   }
}

