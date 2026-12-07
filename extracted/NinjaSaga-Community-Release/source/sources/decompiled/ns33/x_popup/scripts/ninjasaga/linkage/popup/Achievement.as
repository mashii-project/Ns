package ninjasaga.linkage.popup
{
   import com.utils.Mixer;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.media.Sound;
   import ninjasaga.Central;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol10")]
   public class Achievement extends MovieClip
   {
      
      public var animationMc:MovieClip;
      
      public var iconHolder:MovieClip;
      
      private var achievementId:int = 0;
      
      public function Achievement()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,17,this.frame18,33,this.frame34,128,this.frame129);
      }
      
      public function show() : void
      {
         this.proc();
      }
      
      private function proc() : void
      {
         if(Central.main.achievement.gotAchievement.length == 0)
         {
            this.gotoAndStop("idle");
            return;
         }
         if(Central.main.achievement.gotAchievement.length > 0 && this.achievementId == 0)
         {
            this.achievementId = Central.main.achievement.gotAchievement.shift();
            if(this.achievementId > 0)
            {
               this.gotoAndPlay("show");
               return;
            }
         }
      }
      
      private function onShow() : void
      {
         var icon:MovieClip = null;
         var iconPath:String = null;
         var achievementData:Object = Central.main.ACHIEVEMENT_DATA.find(this.achievementId);
         if(achievementData)
         {
            icon = Central.main.getLib("LoadingMc");
            iconPath = "ach_" + achievementData.id;
            Central.main.proc.loadIcon(iconPath,icon,iconPath,null);
            this["iconHolder"].addChild(icon);
            this.playSoundFile(1);
         }
      }
      
      private function showText() : void
      {
         var achievementData:Object = Central.main.ACHIEVEMENT_DATA.find(this.achievementId);
         if(achievementData)
         {
            this["animationMc"]["nameTxt"].htmlText = achievementData.name;
         }
      }
      
      private function onFinish() : void
      {
         Out.debug(this,"onFinish");
         this.achievementId = 0;
         this.proc();
      }
      
      private function playSoundFile(id:int) : void
      {
         switch(id)
         {
            case 1:
               Mixer.getInstance().playSound(Sound(Central.main.getLib("OpenScroll")));
               break;
            case 2:
               Mixer.getInstance().playSound(Sound(Central.main.getLib("okami_1_56")));
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         this.onShow();
      }
      
      internal function frame18() : *
      {
         this.showText();
      }
      
      internal function frame34() : *
      {
         this.playSoundFile(2);
      }
      
      internal function frame129() : *
      {
         this.onFinish();
      }
   }
}

