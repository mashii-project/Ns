package amf
{
   import Managers.AppManager;
   import Panels.ReconnectNotice;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.events.NetStatusEvent;
   import flash.net.NetConnection;
   import flash.net.Responder;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class amfConnect
   {
      
      private var remotingGateway:String;
      
      private var netConnect:NetConnection;
      
      private var amfName:String;
      
      private var amfParameter:Array;
      
      private var amfCallback:Function;
      
      private var amfErrorCallback:Function;
      
      private var autoReconnect:Boolean;
      
      private var maxReconnectAttempt:int = 6;
      
      private var reconnectAttempt:int = 0;
      
      private var reconnectDelay:int = 5000;
      
      private var reconnectTimeout:uint;
      
      private var popupNotice:MovieClip;
      
      public function amfConnect()
      {
         super();
         this.remotingGateway = "https://game-ninjasage.mash99.my.id/amf";
         this.netConnect = new NetConnection();
      }
      
      public function service(param1:String, param2:Array, param3:Function, param4:Boolean = false, param5:Function = null) : void
      {
         this.reconnectAttempt = 0;
         this.amfName = param1;
         this.amfParameter = param2;
         this.amfCallback = param3;
         this.autoReconnect = param4;
         this.amfErrorCallback = param5;
         this.connectAmf();
      }
      
      private function connectAmf() : void
      {
         this.netConnect.addEventListener(NetStatusEvent.NET_STATUS,this.connectionHandler,false,0,true);
         this.netConnect.connect(this.remotingGateway);
         this.netConnect.call(this.amfName,new Responder(this.successfulResult,this.erroneousResult),this.amfParameter);
      }
      
      private function connectionHandler(param1:NetStatusEvent) : void
      {
         if(param1.info.code == "NetConnection.Call.Failed" || param1.info.code == "NetConnection.Connect.Closed")
         {
            if(Boolean(this.amfErrorCallback))
            {
               this.amfErrorCallback(param1.info);
            }
            this.tryReconnect();
         }
         else
         {
            this.cleanup();
         }
      }
      
      private function tryReconnect() : *
      {
         if(!this.autoReconnect)
         {
            this.cleanup();
            return;
         }
         ++this.reconnectAttempt;
         if(this.reconnectAttempt <= this.maxReconnectAttempt)
         {
            AppManager.getInstance().main.showMessage("Reconnecting...");
            clearTimeout(this.reconnectTimeout);
            this.reconnectTimeout = setTimeout(this.connectAmf,this.reconnectDelay);
            return;
         }
         this.showReconnectNotice();
      }
      
      private function showReconnectNotice() : void
      {
         if(this.reconnectTimeout)
         {
            clearTimeout(this.reconnectTimeout);
         }
         this.netConnect.removeEventListener(NetStatusEvent.NET_STATUS,this.connectionHandler);
         this.netConnect.close();
         this.popupNotice = new ReconnectNotice();
         this.popupNotice.txt_msg.text = "Connection error, please reconnect.";
         this.popupNotice.btn_reconnect.addEventListener(MouseEvent.CLICK,this.reconnect);
         AppManager.getInstance().main.loader.addChild(this.popupNotice);
      }
      
      private function reconnect(param1:MouseEvent) : void
      {
         this.connectAmf();
         this.closeReconnectNotice();
      }
      
      private function successfulResult(param1:Object) : void
      {
         if(Boolean(this.amfCallback))
         {
            this.amfCallback(param1);
         }
         this.cleanup();
      }
      
      private function erroneousResult(param1:*) : void
      {
         if(Boolean(this.amfErrorCallback))
         {
            this.amfErrorCallback(param1);
         }
         this.cleanup();
      }
      
      private function closeReconnectNotice() : void
      {
         if(this.popupNotice)
         {
            GF.removeAllChild(this.popupNotice);
            this.popupNotice.btn_reconnect.removeEventListener(MouseEvent.CLICK,this.reconnect);
            this.popupNotice.txt_msg.text = "";
            this.popupNotice = null;
         }
      }
      
      private function cleanup() : void
      {
         if(this.reconnectTimeout)
         {
            clearTimeout(this.reconnectTimeout);
         }
         this.reconnectTimeout = null;
         if(this.netConnect)
         {
            this.netConnect.removeEventListener(NetStatusEvent.NET_STATUS,this.connectionHandler);
            this.netConnect.close();
         }
         this.netConnect = null;
         this.closeReconnectNotice();
         this.popupNotice = null;
         this.amfName = null;
         this.amfCallback = null;
         this.amfErrorCallback = null;
         this.amfParameter = null;
      }
   }
}

