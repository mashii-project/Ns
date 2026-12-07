package ninjasaga.base
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import gs.TweenLite;
   import ninjasaga.data.PositionType;
   
   public class ActionController extends MovieClip
   {
      
      protected var actionFinish_CB:Function = null;
      
      protected var attackHit_CB:Function = null;
      
      protected var foPoint:Point;
      
      protected var foStartPoint:Point;
      
      protected var foTargetPoint:Point;
      
      private const FRAME_RATE:uint = 24;
      
      public function ActionController()
      {
         super();
      }
      
      protected function playFlyingObject(param1:MovieClip) : void
      {
         var _loc2_:Point = null;
         var _loc3_:Point = null;
         var _loc4_:Point = null;
         if(this.foStartPoint != null)
         {
            _loc2_ = this.globalToLocal(this.foStartPoint);
            param1.x = _loc2_.x;
            param1.y = _loc2_.y;
         }
         if(this.foTargetPoint != null)
         {
            _loc3_ = this.globalToLocal(this.foTargetPoint);
            param1.x = _loc3_.x;
            param1.y = _loc3_.y;
         }
         param1.gotoAndPlay(2);
         if(this.foPoint != null)
         {
            _loc4_ = this.globalToLocal(this.foPoint);
            TweenLite.to(param1,param1.totalFrames / this.FRAME_RATE,{
               "x":_loc4_.x,
               "y":_loc4_.y
            });
         }
      }
      
      public function gotoPlay(param1:Object, param2:Point) : void
      {
         if(param1.posType == PositionType.RANGE_1)
         {
            this.foPoint = param2;
         }
         if(param1.posType == PositionType.RANGE_2)
         {
            this.foStartPoint = param2;
         }
         if(param1.posType == PositionType.RANGE_3)
         {
            this.foTargetPoint = param2;
         }
         this.gotoAndPlay(param1.animation);
      }
      
      public function gotoStandby() : void
      {
         this.gotoAndPlay("standby");
      }
      
      public function gotoHit() : void
      {
         this.gotoAndPlay("hit");
      }
      
      public function gotoDead() : void
      {
         this.gotoAndPlay("dead");
      }
      
      public function gotoAction(param1:String) : void
      {
         this.gotoAndPlay(param1);
      }
      
      protected function onAttackHit() : void
      {
         if(this.attackHit_CB != null)
         {
            this.attackHit_CB();
         }
      }
      
      protected function onActionFinish() : void
      {
         this.stop();
         if(this.actionFinish_CB != null)
         {
            this.actionFinish_CB();
         }
      }
      
      public function setActionFinishCB(param1:Function) : void
      {
         this.actionFinish_CB = param1;
      }
      
      public function setAttackHitCB(param1:Function) : void
      {
         this.attackHit_CB = param1;
      }
   }
}

