package popup_4th_claim_code_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.geom.Point;
   
   [SWF(width="960", height="780", backgroundColor="#998e89", frameRate="24")]
   public dynamic class MainTimeline extends MovieClip
   {
      
      public function MainTimeline()
      {
         super();
         addEventListener(Event.ADDED_TO_STAGE,this.__setPerspectiveProjection_);
      }
      
      public function __setPerspectiveProjection_(param1:Event) : void
      {
         root.transform.perspectiveProjection.fieldOfView = 145;
         root.transform.perspectiveProjection.projectionCenter = new Point(240,160);
      }
   }
}

