package id.ninjasage.tasks.core
{
   import Storage.Character;
   import br.com.stimuli.loading.BulkLoader;
   import flash.events.ErrorEvent;
   import flash.events.EventDispatcher;
   import id.ninjasage.tasks.ITask;
   import id.ninjasage.tasks.TaskEvent;
   
   public class ImageDownloadTask extends EventDispatcher implements ITask
   {
      
      private var splash:*;
      
      private var tempLoader:*;
      
      private var data:*;
      
      private var main:*;
      
      private var loaded:* = 0;
      
      public function ImageDownloadTask(param1:*)
      {
         super();
         this.main = param1;
         this.tempLoader = BulkLoader.createUniqueNamedLoader(12,BulkLoader.LOG_INFO);
      }
      
      public function start(param1:*) : *
      {
         this.splash = param1;
         param1.status("Loading events images...");
         this.main.amf_manager.service("EventsService.get",null,this.eventDataResponse,true,this.errorGetEvent);
      }
      
      public function errorGetEvent(param1:*) : *
      {
         this.splash.status("Unable to get event images.");
         this.complete();
      }
      
      private function eventDataResponse(param1:*) : *
      {
         if(Boolean(param1) && Boolean(param1.hasOwnProperty("status")) && param1.status == 1)
         {
            this.data = param1.events;
            this.loadImages();
         }
         else
         {
            this.complete();
         }
      }
      
      private function loadImages() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         if(Boolean(this.data.hasOwnProperty("seasonal")) && Boolean(this.data.seasonal is Array) && this.data.seasonal.length > 0)
         {
            this.loaded = 0;
            _loc1_ = 0;
            while(_loc1_ < this.data.seasonal.length)
            {
               _loc2_ = "img:" + _loc1_;
               _loc3_ = this.tempLoader.add(this.data.seasonal[_loc1_].img,{
                  "id":_loc2_,
                  "type":BulkLoader.TYPE_IMAGE,
                  "maxTries":0
               });
               this.tempLoader.get(_loc2_).addEventListener(BulkLoader.COMPLETE,this.completeImg,false,0,true);
               this.tempLoader.get(_loc2_).addEventListener(BulkLoader.ERROR,this.errImg,false,0,true);
               _loc1_++;
            }
            this.tempLoader.addEventListener(BulkLoader.COMPLETE,this.onImageComplete);
            this.splash.startSubProgress();
            this.tempLoader.start();
         }
         else
         {
            this.complete();
         }
      }
      
      internal function completeImg(param1:*) : *
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         var _loc3_:* = int(param1.target.id.split(":")[1]);
         this.data.seasonal[_loc3_].image = param1.target.content;
         this.checkComplete();
      }
      
      internal function errImg(param1:*) : *
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         this.checkComplete();
      }
      
      internal function checkComplete() : *
      {
         ++this.loaded;
         var _loc1_:* = Math.floor(this.loaded / Math.max(1,this.data.seasonal.length));
         this.splash.status("Loading events images... (" + _loc1_ * 100 + "%)");
         this.splash.increase(_loc1_);
         if(this.loaded >= this.data.seasonal.length)
         {
            Character.event_data = this.data;
            this.complete();
         }
      }
      
      internal function onImageComplete(param1:*) : void
      {
         this.complete();
      }
      
      internal function onImageError(param1:ErrorEvent) : void
      {
         this.complete();
      }
      
      private function onLoadError(param1:ErrorEvent) : *
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         this.complete();
      }
      
      public function complete() : *
      {
         this.splash.reset();
         dispatchEvent(new TaskEvent(TaskEvent.COMPLETE));
         this.destroy();
      }
      
      public function destroy() : *
      {
         this.tempLoader.removeEventListener(BulkLoader.COMPLETE,this.onImageComplete);
         this.tempLoader.removeEventListener(BulkLoader.ERROR,this.onImageError);
         this.tempLoader.clear();
         this.tempLoader = null;
         this.splash = null;
         this.data = null;
         this.main = null;
      }
   }
}

