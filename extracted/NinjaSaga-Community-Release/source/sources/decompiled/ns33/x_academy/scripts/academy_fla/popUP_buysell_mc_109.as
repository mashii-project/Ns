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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol347")]
   public dynamic class popUP_buysell_mc_109 extends MovieClip
   {
      
      public var box_layer:MovieClip;
      
      public var cooldownTxt:TextField;
      
      public var cpTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var iconChakra:MovieClip;
      
      public var iconMC:MovieClip;
      
      public var noBtn:SimpleButton;
      
      public var iconLv:MovieClip;
      
      public var levelTxt:TextField;
      
      public var title:TextField;
      
      public var healTxt:TextField;
      
      public var healIcon:MovieClip;
      
      public var iconCooldown:MovieClip;
      
      public var damageTxt:TextField;
      
      public var nameTxt:TextField;
      
      public var damageIcon:MovieClip;
      
      public function popUP_buysell_mc_109()
      {
         super();
         addFrameScript(0,frame1,5,frame6);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.stop();
         MovieClip(parent).confirmTrainSkill(this);
      }
   }
}

