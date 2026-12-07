package arena_fla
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol111")]
   public dynamic class lockscopy2_25 extends MovieClip
   {
      
      public var display_left11:MovieClip;
      
      public var display_left31:MovieClip;
      
      public var display_right21:MovieClip;
      
      public var display_right31:MovieClip;
      
      public var display_left21:MovieClip;
      
      public var display_right22:MovieClip;
      
      public var display_left33:MovieClip;
      
      public var display_right32:MovieClip;
      
      public var display_left32:MovieClip;
      
      public var display_right33:MovieClip;
      
      public var display_right11:MovieClip;
      
      public var display_left22:MovieClip;
      
      public var myP1:MovieClip;
      
      public var myGGP1:MovieClip;
      
      public var myP2:MovieClip;
      
      public var myGGP2:MovieClip;
      
      public var myP3:MovieClip;
      
      public var myGGP3:MovieClip;
      
      public function lockscopy2_25()
      {
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,3,this.frame4);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
         this.myP1 = MovieClip(parent);
         this.myGGP1 = MovieClip(MovieClip(this.myP1.parent).parent);
         this.myGGP1.on1vs1(this.myP1);
      }
      
      internal function frame3() : *
      {
         stop();
         this.myP2 = MovieClip(parent);
         this.myGGP2 = MovieClip(MovieClip(this.myP2.parent).parent);
         this.myGGP2.on2vs2(this.myP2);
      }
      
      internal function frame4() : *
      {
         stop();
         this.myP3 = MovieClip(parent);
         this.myGGP3 = MovieClip(MovieClip(this.myP3.parent).parent);
         this.myGGP3.on3vs3(this.myP3);
      }
   }
}

