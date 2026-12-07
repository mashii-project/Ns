package br.com.stimuli.loading.loadingtypes
{
   import br.com.stimuli.loading.BulkLoader;
   import flash.display.*;
   import flash.events.*;
   import flash.net.*;
   import flash.utils.*;
   import ninjasaga.Central;
   
   public class ImageItem extends LoadingItem
   {
      
      public var loader:Loader;
      
      // GENJUTSU: a sealed file of a protected build (Central.gjSealed) comes as bytes first
      private var gjRaw:URLLoader;
      
      private var gjRel:String;
      
      public function ImageItem(param1:URLRequest, param2:String, param3:String)
      {
         specificAvailableProps = [BulkLoader.CONTEXT];
         super(param1,param2,param3);
      }
      
      override public function _parseOptions(param1:Object) : Array
      {
         context = param1[BulkLoader.CONTEXT] || null;
         return super._parseOptions(param1);
      }
      
      override public function load() : void
      {
         super.load();
         this.loader = new Loader();
         // GENJUTSU: sealed: fetched as bytes, opened in memory, started with loadBytes
         this.gjRel = Central.gjSealed(url.url);
         if(this.gjRel != null)
         {
            this.loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onCompleteHandler,false,0,true);
            this.loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false,100,true);
            this.gjRaw = new URLLoader();
            this.gjRaw.dataFormat = URLLoaderDataFormat.BINARY;
            this.gjRaw.addEventListener(ProgressEvent.PROGRESS,onProgressHandler,false,0,true);
            this.gjRaw.addEventListener(Event.COMPLETE,this.gjOnRaw,false,0,true);
            this.gjRaw.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false,100,true);
            this.gjRaw.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onErrorHandler,false,100,true);
            this.gjRaw.addEventListener(Event.OPEN,onStartedHandler,false,0,true);
            this.gjRaw.load(url);
            return;
         }
         this.loader.contentLoaderInfo.addEventListener(ProgressEvent.PROGRESS,onProgressHandler,false,0,true);
         this.loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onCompleteHandler,false,0,true);
         this.loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false,100,true);
         this.loader.contentLoaderInfo.addEventListener(Event.OPEN,onStartedHandler,false,0,true);
         this.loader.contentLoaderInfo.addEventListener(HTTPStatusEvent.HTTP_STATUS,super.onHttpStatusHandler,false,0,true);
         this.loader.load(url,context);
      }
      
      // GENJUTSU: the sealed bytes are here
      private function gjOnRaw(param1:Event) : void
      {
         var _loc2_:ByteArray = null;
         try
         {
            // a file left open in a sealed folder starts as it is
            _loc2_ = this.gjRaw.data as ByteArray;
            if(Central.gjIsSealed(_loc2_))
            {
               _loc2_ = Central.gjOpen(_loc2_,this.gjRel);
            }
         }
         catch(e:Error)
         {
            _loc2_ = null;
         }
         this.gjRaw = null;
         if(_loc2_ == null)
         {
            this.onErrorHandler(new IOErrorEvent(IOErrorEvent.IO_ERROR,false,false,"this file does not open here"));
            return;
         }
         this.loader.loadBytes(_loc2_,context);
      }
      
      public function _onHttpStatusHandler(param1:HTTPStatusEvent) : void
      {
         _httpStatus = param1.status;
         dispatchEvent(param1);
      }
      
      override public function onErrorHandler(param1:Event) : void
      {
         super.onErrorHandler(param1);
      }
      
      override public function onCompleteHandler(param1:Event) : void
      {
         var evt:Event = param1;
         try
         {
            _content = this.loader.content;
         }
         catch(err:Error)
         {
            trace("BulkLoader (Error) :: " + this + " :: onCompleteHandler :: error >> " + err);
            _content = new MovieClip();
         }
         super.onCompleteHandler(evt);
      }
      
      override public function stop() : void
      {
         try
         {
            if(this.gjRaw)
            {
               this.gjRaw.close(); // GENJUTSU
            }
            if(this.loader)
            {
               this.loader.close();
            }
         }
         catch(e:Error)
         {
         }
         super.stop();
      }
      
      override public function cleanListeners() : void
      {
         var _loc1_:Object = null;
         if(this.loader)
         {
            _loc1_ = this.loader.contentLoaderInfo;
            _loc1_.removeEventListener(ProgressEvent.PROGRESS,onProgressHandler,false);
            _loc1_.removeEventListener(Event.COMPLETE,this.onCompleteHandler,false);
            _loc1_.removeEventListener(IOErrorEvent.IO_ERROR,this.onErrorHandler,false);
            _loc1_.removeEventListener(BulkLoader.OPEN,onStartedHandler,false);
            _loc1_.removeEventListener(HTTPStatusEvent.HTTP_STATUS,super.onHttpStatusHandler,false);
         }
      }
      
      override public function isImage() : Boolean
      {
         return type == BulkLoader.TYPE_IMAGE;
      }
      
      override public function isSWF() : Boolean
      {
         return type == BulkLoader.TYPE_MOVIECLIP;
      }
      
      override public function destroy() : void
      {
         this.stop();
         this.cleanListeners();
         _content = null;
         this.loader = null;
      }
   }
}

