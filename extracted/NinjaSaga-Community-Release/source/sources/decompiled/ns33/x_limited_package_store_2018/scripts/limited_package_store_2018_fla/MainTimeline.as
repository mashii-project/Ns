package limited_package_store_2018_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.geom.Point;
   import ninjasaga.linkage.LimitSkill2018;
   
   [SWF(width="960", height="550", backgroundColor="#ffffff", frameRate="24")]
   public dynamic class MainTimeline extends MovieClip
   {
      
      public var FatherDays2017_icon:MovieClip;
      
      public var panel:LimitSkill2018;
      
      public function MainTimeline()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.__setPerspectiveProjection_);
      }
      
      public function __setPerspectiveProjection_(param1:Event) : void
      {
         root.transform.perspectiveProjection.fieldOfView = 84.51821;
         root.transform.perspectiveProjection.projectionCenter = new Point(275,200);
      }
   }
}

