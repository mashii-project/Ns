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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol324")]
   public dynamic class buyType_111 extends MovieClip
   {
      
      public var requireTxt:TextField;
      
      public var tokenMc2:MovieClip;
      
      public var kunaiBtn:MovieClip;
      
      public var ortxt:TextField;
      
      public var buyBtn:MovieClip;
      
      public var kunaiMc:MovieClip;
      
      public var requireTxt2:TextField;
      
      public var tokenMc:MovieClip;
      
      public var tokenBtn:MovieClip;
      
      public function buyType_111()
      {
         super();
         addFrameScript(0,frame1,4,frame5);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent.parent).initConfirmTrainSkill(this);
         stop();
      }
   }
}

