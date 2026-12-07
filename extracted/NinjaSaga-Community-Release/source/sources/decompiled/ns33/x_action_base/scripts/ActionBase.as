package
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import ninjasaga.base.SkillBase;
   import ninjasaga.data.PositionType;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol189")]
   public class ActionBase extends SkillBase
   {
      
      public var right_lower_leg:MovieClip;
      
      public var right_shoe:MovieClip;
      
      public var right_hand:MovieClip;
      
      public var left_shoe:MovieClip;
      
      public var back_hair:MovieClip;
      
      public var left_lower_leg:MovieClip;
      
      public var upper_body:MovieClip;
      
      public var right_upper_arm:MovieClip;
      
      public var handweapon:MovieClip;
      
      public var left_upper_leg:MovieClip;
      
      public var hitAreaMc:MovieClip;
      
      public var lower_body:MovieClip;
      
      public var head:MovieClip;
      
      public var left_lower_arm:MovieClip;
      
      public var left_upper_arm:MovieClip;
      
      public var right_upper_leg:MovieClip;
      
      public var shadow:MovieClip;
      
      public var throw02Mc:MovieClip;
      
      public var left_hand:MovieClip;
      
      public var weapon:MovieClip;
      
      public var skirt:MovieClip;
      
      public var back:MovieClip;
      
      public var right_lower_arm:MovieClip;
      
      public function ActionBase()
      {
         super();
         addFrameScript(0,frame1,2,frame3,3,frame4,8,frame9,32,frame33,44,frame45,53,frame54,64,frame65,82,frame83,99,frame100,117,frame118,132,frame133,147,frame148,163,frame164,176,frame177,199,frame200,211,frame212,228,frame229,239,frame240,256,frame257,278,frame279,299,frame300,320,frame321,321,frame322,339,frame340,366,frame367,390,frame391,396,frame397,415,frame416,426,frame427,447,frame448,479,frame480,502,frame503,519,frame520,551,frame552,579,frame580,599,frame600,644,frame645,694,frame695,736,frame737,748,frame749,756,frame757,773,frame774,798,frame799,824,frame825);
      }
      
      private function showThrownWeapon() : void
      {
         this["throwMc"].gotoAndPlay(2);
      }
      
      public function gotoPlay(param1:Object, param2:Point) : void
      {
         if(param1.posType == PositionType.RANGE_1)
         {
            this.foPoint = param2;
         }
         this.gotoAndPlay(param1.animation);
      }
      
      public function gotoRun() : void
      {
         this.gotoAndPlay(Timeline.RUN);
      }
      
      public function gotoSkip() : void
      {
         this.gotoAndPlay("skip");
      }
      
      public function gotoStand() : void
      {
         this.gotoAndStop(Timeline.STAND);
      }
      
      public function gotoStandby() : void
      {
         this.gotoAndPlay(Timeline.STANDBY);
      }
      
      public function gotoAttack() : void
      {
         this.gotoAndPlay("attack_01");
      }
      
      public function gotoCharge() : void
      {
         this.gotoAndPlay(Timeline.CHARGE);
      }
      
      public function gotoWin() : void
      {
         this.gotoAndPlay(Timeline.WIN);
      }
      
      public function gotoHit() : void
      {
         this.gotoAndPlay(Timeline.HIT);
      }
      
      public function gotoDead() : void
      {
         this.gotoAndPlay(Timeline.DEAD);
      }
      
      public function gotoAction(param1:String) : void
      {
         this.gotoAndPlay(param1);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame3() : *
      {
         this.gotoAndStop("stand");
      }
      
      internal function frame4() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.gotoAndStop("skill_stand");
      }
      
      internal function frame33() : *
      {
         this.gotoAndPlay("standby");
      }
      
      internal function frame45() : *
      {
         this.gotoAndPlay("run");
      }
      
      internal function frame54() : *
      {
         this.onAttackHit();
      }
      
      internal function frame65() : *
      {
         this.onActionFinish();
      }
      
      internal function frame83() : *
      {
         this.onAttackHit();
      }
      
      internal function frame100() : *
      {
         this.onActionFinish();
      }
      
      internal function frame118() : *
      {
         this.onAttackHit();
      }
      
      internal function frame133() : *
      {
         this.onActionFinish();
      }
      
      internal function frame148() : *
      {
         this.onAttackHit();
      }
      
      internal function frame164() : *
      {
         this.onActionFinish();
      }
      
      internal function frame177() : *
      {
         this.onAttackHit();
      }
      
      internal function frame200() : *
      {
         this.onActionFinish();
      }
      
      internal function frame212() : *
      {
         this.onAttackHit();
      }
      
      internal function frame229() : *
      {
         this.onActionFinish();
      }
      
      internal function frame240() : *
      {
         this.onAttackHit();
      }
      
      internal function frame257() : *
      {
         this.onActionFinish();
      }
      
      internal function frame279() : *
      {
         this.stop();
         this.onActionFinish();
      }
      
      internal function frame300() : *
      {
         this.onActionFinish();
      }
      
      internal function frame321() : *
      {
         this.stop();
         this.onActionFinish();
      }
      
      internal function frame322() : *
      {
         this.stop();
         this.onActionFinish();
      }
      
      internal function frame340() : *
      {
         this.stop();
      }
      
      internal function frame367() : *
      {
         this.onActionFinish();
      }
      
      internal function frame391() : *
      {
         this.onAttackHit();
      }
      
      internal function frame397() : *
      {
         this.onActionFinish();
      }
      
      internal function frame416() : *
      {
         this.onAttackHit();
      }
      
      internal function frame427() : *
      {
         this.onActionFinish();
      }
      
      internal function frame448() : *
      {
         this.gotoAndPlay("halloween_self_standby");
      }
      
      internal function frame480() : *
      {
         this.gotoAndPlay("halloween_dead_standby");
      }
      
      internal function frame503() : *
      {
         this.onAttackHit();
      }
      
      internal function frame520() : *
      {
         this.onActionFinish();
      }
      
      internal function frame552() : *
      {
         this.onAttackHit();
      }
      
      internal function frame580() : *
      {
         this.onActionFinish();
      }
      
      internal function frame600() : *
      {
         this.onActionFinish();
      }
      
      internal function frame645() : *
      {
         this.onActionFinish();
      }
      
      internal function frame695() : *
      {
         this.onActionFinish();
      }
      
      internal function frame737() : *
      {
         this.onAttackHit();
      }
      
      internal function frame749() : *
      {
         this.onActionFinish();
      }
      
      internal function frame757() : *
      {
         this.onAttackHit();
      }
      
      internal function frame774() : *
      {
         this.onActionFinish();
      }
      
      internal function frame799() : *
      {
         this.onAttackHit();
      }
      
      internal function frame825() : *
      {
         this.onActionFinish();
      }
   }
}

