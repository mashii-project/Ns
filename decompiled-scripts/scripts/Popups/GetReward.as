package Popups
{
   import Managers.NinjaSage;
   import NinjaSage_fla.getrewardbackground_1940;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.system.System;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol5738")]
   public class GetReward extends MovieClip
   {
      
      public var backgroundMC:getrewardbackground_1940;
      
      public var bg:MovieClip;
      
      public var btn_close:SimpleButton;
      
      public var btn_confirm:SimpleButton;
      
      public var rewardMC:MovieClip;
      
      public var txt_description:TextField;
      
      public var txt_title:TextField;
      
      public function GetReward()
      {
         super();
         this.btn_close.addEventListener(MouseEvent.CLICK,this.closePop);
         this.bg.addEventListener(MouseEvent.CLICK,this.closePop);
         this.btn_confirm.addEventListener(MouseEvent.CLICK,this.closePop);
      }
      
      public function destroy() : void
      {
         this.btn_confirm.removeEventListener(MouseEvent.CLICK,this.closePop);
         this.btn_close.removeEventListener(MouseEvent.CLICK,this.closePop);
         this.bg.removeEventListener(MouseEvent.CLICK,this.closePop);
         var _loc1_:int = 0;
         while(_loc1_ < this.rewardMC.currentFrame)
         {
            this.rewardMC["iconMC" + _loc1_].icon.tooltip = null;
            this.rewardMC["iconMC" + _loc1_].skillIcon.tooltip = null;
            GF.removeAllChild(this.rewardMC["iconMC" + _loc1_].icon.iconHolder);
            GF.removeAllChild(this.rewardMC["iconMC" + _loc1_].skillIcon.iconHolder);
            _loc1_++;
         }
         NinjaSage.clearLoader();
         GF.removeAllChild(this);
         System.gc();
      }
      
      internal function closePop(param1:MouseEvent) : void
      {
         this.destroy();
      }
   }
}

