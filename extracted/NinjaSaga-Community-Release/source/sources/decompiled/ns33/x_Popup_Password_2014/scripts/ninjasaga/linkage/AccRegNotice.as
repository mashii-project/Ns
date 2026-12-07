package ninjasaga.linkage
{
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol68")]
   public class AccRegNotice extends MovieClip
   {
      
      public var panel:MovieClip;
      
      public function AccRegNotice()
      {
         super();
         addFrameScript(0,this.frame1,9,this.frame10,15,this.frame16,28,this.frame29);
      }
      
      public function show() : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      private function onShowSignupNotice(mc:MovieClip) : void
      {
         Out.debug(this,"onShowSignupNotice");
         var txtWarning:TextField = this["panel"]["panel"]["lbl_createcharacter"];
         txtWarning.text = Central.main.langLib.get(1811);
         this["panel"]["panel"]["btnClose"].addEventListener(MouseEvent.CLICK,this.onCloseClick);
         Central.main.initButton(this["panel"]["panel"]["btnOk"],this.onOkClick,ButtonData.OK);
         Central.main.initButton(this["panel"]["panel"]["btnSignUpLater"],this.onSignUpLaterClick,Central.main.langLib.get(1817));
         this["panel"]["panel"]["maskedPicMc"]["txtGamePlay"].text = Central.main.langLib.get(1824)[0];
         this["panel"]["panel"]["maskedPicMc"]["txtSecureCode"].text = Central.main.langLib.get(1824)[1];
         this["panel"]["panel"]["maskedPicMc"]["txtPlay"].text = Central.main.langLib.get(1824)[2];
      }
      
      private function onCloseClick(evt:MouseEvent) : void
      {
         this.confirmPlayerRead();
      }
      
      private function onOkClick(evt:MouseEvent) : void
      {
         Central.main.callJS("PopupRegistration");
         this.confirmPlayerRead();
      }
      
      private function onSignUpLaterClick(evt:MouseEvent) : void
      {
         this.confirmPlayerRead();
      }
      
      private function confirmPlayerRead() : void
      {
         Central.main.confirmPlayerReadRegAccNotice();
         this.hide();
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.proc.streamStartEvents();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame10() : *
      {
         this.onShowSignupNotice(this);
      }
      
      internal function frame16() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

