package academy_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.media.*;
   import flash.net.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.system.*;
   import flash.text.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol80")]
   public dynamic class progress_bar_mc_2_103 extends MovieClip
   {
      
      public var timeTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var skillNameTxt:TextField;
      
      public var percentBar:MovieClip;
      
      public var instantLearnBtn:MovieClip;
      
      public function progress_bar_mc_2_103()
      {
         super();
         addFrameScript(0,frame1);
      }
      
      internal function frame1() : *
      {
         this.stop();
         MovieClip(this.parent.parent).initinstantLearnBtn();
      }
   }
}

