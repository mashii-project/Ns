package id.ninjasage
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileMode;
   import flash.filesystem.FileStream;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   
   public class StoreAsset
   {
      
      private var url:String;
      
      private var urlLoader:URLLoader;
      
      private var path:File;
      
      private var fs:FileStream;
      
      public function StoreAsset(param1:String, param2:File)
      {
         super();
         this.url = param1;
         this.path = param2;
      }
      
      public static function download(param1:String, param2:File) : void
      {
         var _loc3_:StoreAsset = new StoreAsset(param1,param2);
         _loc3_.store();
      }
      
      private function store() : void
      {
         var urlRequest:URLRequest;
         if(!this.url || !this.path)
         {
            return;
         }
         urlRequest = new URLRequest(this.url);
         this.urlLoader = new URLLoader();
         this.urlLoader.dataFormat = URLLoaderDataFormat.BINARY;
         this.urlLoader.addEventListener(Event.COMPLETE,this.onComplete);
         this.urlLoader.addEventListener(IOErrorEvent.IO_ERROR,this.onError);
         try
         {
            this.urlLoader.load(urlRequest);
         }
         catch(error:Error)
         {
            Log.error(this,"Unable to store assets:",this.url,error);
            destroy();
         }
      }
      
      private function onComplete(param1:Event) : void
      {
         if(!param1.target.hasOwnProperty("data"))
         {
            Log.error(this,"Unable to save:",this.url);
            this.destroy();
            return;
         }
         this.fs = new FileStream();
         this.fs.addEventListener(IOErrorEvent.IO_ERROR,this.onFileSaveError);
         this.fs.open(this.path,FileMode.WRITE);
         this.fs.writeBytes(param1.target.data);
         this.fs.close();
         this.destroy();
      }
      
      private function onFileSaveError(param1:IOErrorEvent) : void
      {
         Log.error(this,"Unable to open/save to a file:",this.url,this.path,param1.toString());
         this.destroy();
      }
      
      private function onError(param1:IOErrorEvent) : void
      {
         Log.error(this,"Download error:",this.url,param1.toString());
         this.destroy();
      }
      
      private function destroy() : void
      {
         if(this.urlLoader)
         {
            this.urlLoader.removeEventListener(Event.COMPLETE,this.onComplete);
            this.urlLoader.removeEventListener(IOErrorEvent.IO_ERROR,this.onError);
            this.urlLoader.close();
            this.urlLoader = null;
         }
         if(this.fs)
         {
            this.fs.removeEventListener(IOErrorEvent.IO_ERROR,this.onFileSaveError);
            this.fs = null;
         }
         this.path = null;
         this.url = null;
      }
   }
}

