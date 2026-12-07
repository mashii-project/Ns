package mission_01_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.desktop.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.globalization.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.sensors.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.engine.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol249")]
   public dynamic class mission_01_2 extends MovieClip
   {
      
      public var displayFireTxt:TextField;
      
      public var elementWindTxt:TextField;
      
      public var displayTxt:TextField;
      
      public var elementWaterTxt:TextField;
      
      public var displayEarthTxt:TextField;
      
      public var btnWind:MovieClip;
      
      public var btnEarth:MovieClip;
      
      public var btnWater:MovieClip;
      
      public var elementEarthTxt:TextField;
      
      public var btnFire:MovieClip;
      
      public var popupElementMc:MovieClip;
      
      public var okBtn:MovieClip;
      
      public var displayWindTxt:TextField;
      
      public var displayWaterTxt:TextField;
      
      public var btnLightning:MovieClip;
      
      public var elementTxt:TextField;
      
      public var titleTxt:TextField;
      
      public var elementFireTxt:TextField;
      
      public var skipBtn:MovieClip;
      
      public var displayLightningTxt:TextField;
      
      public var elementLightningTxt:TextField;
      
      public var bgMouseOver:MovieClip;
      
      public var popupPillFullMc:MovieClip;
      
      public function mission_01_2()
      {
         super();
         addFrameScript(0,this.frame1,32,this.frame33,90,this.frame91,149,this.frame150,199,this.frame200,289,this.frame290,375,this.frame376,376,this.frame377,377,this.frame378,378,this.frame379,379,this.frame380,380,this.frame381);
      }
      
      internal function frame1() : *
      {
         MovieClip(parent).initSkipBtn(this);
      }
      
      internal function frame33() : *
      {
         MovieClip(parent).initTxt(this,"wind");
      }
      
      internal function frame91() : *
      {
         MovieClip(parent).initTxt(this,"fire");
      }
      
      internal function frame150() : *
      {
         MovieClip(parent).initTxt(this,"earth");
      }
      
      internal function frame200() : *
      {
         MovieClip(parent).initTxt(this,"water");
      }
      
      internal function frame290() : *
      {
         MovieClip(parent).initTxt(this,"lightning");
      }
      
      internal function frame376() : *
      {
         stop();
         MovieClip(parent).initSkillSelection(this);
      }
      
      internal function frame377() : *
      {
         this.stop();
      }
      
      internal function frame378() : *
      {
         this.stop();
      }
      
      internal function frame379() : *
      {
         this.stop();
      }
      
      internal function frame380() : *
      {
         this.stop();
      }
      
      internal function frame381() : *
      {
         this.stop();
      }
   }
}

