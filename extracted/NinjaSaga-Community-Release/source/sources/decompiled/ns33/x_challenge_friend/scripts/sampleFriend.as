package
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol28")]
   public dynamic class sampleFriend extends MovieClip
   {
      
      public var friendNameTxt:TextField;
      
      public var borderMC:MovieClip;
      
      public var photo:MovieClip;
      
      public var restTxt:TextField;
      
      public var lockMC:MovieClip;
      
      public var removeBtn:SimpleButton;
      
      public var levelTxt:MovieClip;
      
      public function sampleFriend()
      {
         super();
         addFrameScript(0,frame1,6,frame7);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame7() : *
      {
         MovieClip(this.parent).onSelect2(this);
      }
   }
}

