package Panel_PVE_2016_fla
{
   import adobe.utils.*;
   import fl.controls.EnhancedTextArea;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol147")]
   public dynamic class chatBox_room_mc_9 extends MovieClip
   {
      
      public var chatDisplayMc:EnhancedTextArea;
      
      public var chatInputMc:TextField;
      
      public function chatBox_room_mc_9()
      {
         super();
         this.__setProp_chatDisplayMc_chatBox_room_mc_Layer1_0();
      }
      
      internal function __setProp_chatDisplayMc_chatBox_room_mc_Layer1_0() : *
      {
         try
         {
            this.chatDisplayMc["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.chatDisplayMc.condenseWhite = false;
         this.chatDisplayMc.editable = false;
         this.chatDisplayMc.enabled = true;
         this.chatDisplayMc.horizontalScrollPolicy = "off";
         this.chatDisplayMc.htmlText = "";
         this.chatDisplayMc.maxChars = 0;
         this.chatDisplayMc.restrict = "";
         this.chatDisplayMc.text = "";
         this.chatDisplayMc.verticalScrollPolicy = "auto";
         this.chatDisplayMc.visible = true;
         this.chatDisplayMc.wordWrap = true;
         try
         {
            this.chatDisplayMc["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
   }
}

