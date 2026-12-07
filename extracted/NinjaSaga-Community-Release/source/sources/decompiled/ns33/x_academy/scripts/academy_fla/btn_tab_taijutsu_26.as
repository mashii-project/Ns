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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol142")]
   public dynamic class btn_tab_taijutsu_26 extends MovieClip
   {
      
      public var txt:TextField;
      
      public var clickMask:MovieClip;
      
      public var btn:MovieClip;
      
      public function btn_tab_taijutsu_26()
      {
         super();
         addFrameScript(0,frame1,5,frame6);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
         this["btn"].gotoAndStop(1);
      }
   }
}

