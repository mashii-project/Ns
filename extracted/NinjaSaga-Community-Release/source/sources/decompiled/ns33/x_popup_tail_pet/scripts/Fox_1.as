package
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol177")]
   public dynamic class Fox_1 extends MovieClip
   {
      
      public var effectMc:MovieClip;
      
      public var hitAreaMc:MovieClip;
      
      public function Fox_1()
      {
         addFrameScript(22,this.frame23,56,this.frame57,95,this.frame96,123,this.frame124,141,this.frame142,154,this.frame155,174,this.frame175,201,this.frame202,239,this.frame240,280,this.frame281,366,this.frame367,396,this.frame397,483,this.frame484,514,this.frame515,531,this.frame532,556,this.frame557,597,this.frame598,618,this.frame619);
         super();
      }
      
      internal function frame23() : *
      {
         gotoAndPlay("standby");
      }
      
      internal function frame57() : *
      {
         this.onAttackHit();
      }
      
      internal function frame96() : *
      {
         this.onActionFinish();
      }
      
      internal function frame124() : *
      {
         this.playFlyingObject(this["effectMc"]);
      }
      
      internal function frame142() : *
      {
         this.onAttackHit();
      }
      
      internal function frame155() : *
      {
         this.onActionFinish();
         this.gotoAndStop(1);
      }
      
      internal function frame175() : *
      {
         this.onAttackHit();
      }
      
      internal function frame202() : *
      {
         this.onActionFinish();
      }
      
      internal function frame240() : *
      {
         this.onAttackHit();
      }
      
      internal function frame281() : *
      {
         this.onActionFinish();
      }
      
      internal function frame367() : *
      {
         this.onAttackHit();
      }
      
      internal function frame397() : *
      {
         this.onActionFinish();
      }
      
      internal function frame484() : *
      {
         this.onAttackHit();
      }
      
      internal function frame515() : *
      {
         this.onActionFinish();
      }
      
      internal function frame532() : *
      {
         this.onActionFinish();
      }
      
      internal function frame557() : *
      {
         this.onActionFinish();
      }
      
      internal function frame598() : *
      {
         this.onActionFinish();
      }
      
      internal function frame619() : *
      {
         this.stop();
         this.onActionFinish();
      }
   }
}

