package Panels
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol5669")]
   public class GetNotice extends MovieClip
   {
      
      public var bg:MovieClip;
      
      public var btn_close:SimpleButton;
      
      public var txt_msg:TextField;
      
      public function GetNotice(param1:String)
      {
         super();
         this.txt_msg.text = param1;
         this.btn_close.addEventListener(MouseEvent.CLICK,this.closePanel);
         this.bg.addEventListener(MouseEvent.CLICK,this.closePanel);
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.txt_msg = null;
         this.btn_close.removeEventListener(MouseEvent.CLICK,this.closePanel);
         this.bg.removeEventListener(MouseEvent.CLICK,this.closePanel);
         parent.removeChild(this);
      }
   }
}

