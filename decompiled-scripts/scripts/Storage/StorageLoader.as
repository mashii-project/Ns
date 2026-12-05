package Storage
{
   import Managers.AppManager;
   import Panels.SplashScreen;
   import br.com.stimuli.loading.BulkLoader;
   import com.brokenfunction.json.decodeJson;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.filesystem.File;
   import id.ninjasage.Log;
   import id.ninjasage.Zlib;
   import id.ninjasage.tasks.ITask;
   import id.ninjasage.tasks.TaskEvent;
   
   public class StorageLoader extends EventDispatcher implements ITask
   {
      
      private static var initialized:* = false;
      
      private var listener:*;
      
      private var loader:*;
      
      private var splash:SplashScreen;
      
      private var assetNames:* = ["skills","library","enemy","npc","pet","mission","gamedata","talents","senjutsu","skill-effect","weapon-effect","back_item-effect","accessory-effect","arena-effect","animation"];
      
      private var s:* = {};
      
      public function StorageLoader(param1:* = null)
      {
         super();
         if(initialized)
         {
            throw new Error("Cannot reinit");
         }
         this.listener = param1;
      }
      
      public static function init(param1:* = null) : *
      {
         if(initialized)
         {
            return;
         }
         new StorageLoader(param1).loadAssets();
      }
      
      public static function reload(param1:* = null) : *
      {
         initialized = false;
         new StorageLoader(param1).loadAssets();
      }
      
      public static function get completed() : *
      {
         return StorageLoader.initialized == true;
      }
      
      private function assetPath(param1:*) : *
      {
         return File.applicationDirectory.resolvePath("game_data/" + param1).url;
      }
      
      private function onLoadedStats(param1:*) : *
      {
         Log.debug(this,"Constructing assets");
         if(this.splash)
         {
            this.splash.status("Initializing game assets...");
         }
         SkillLibrary.constructData(this.unpackAsset("skills"));
         Library.constructData(this.unpackAsset("library"));
         EnemyInfo.constructData(this.unpackAsset("enemy"));
         NpcInfo.constructData(this.unpackAsset("npc"));
         PetInfo.constructData(this.unpackAsset("pet"));
         MissionLibrary.constructData(this.unpackAsset("mission"));
         GameData.constructData(this.unpackAsset("gamedata"));
         TalentSkillLevel.constructData(this.unpackAsset("talents"));
         SenjutsuSkillLevel.constructData(this.unpackAsset("senjutsu"));
         SkillBuffs.constructData(this.unpackAsset("skill-effect"));
         WeaponBuffs.constructData(this.unpackAsset("weapon-effect"));
         BackItemBuffs.constructData(this.unpackAsset("back_item-effect"));
         AccessoryBuffs.constructData(this.unpackAsset("accessory-effect"));
         ArenaBuffs.constructData(this.unpackAsset("arena-effect"));
         AnimationLibrary.constructData(this.unpackAsset("animation"));
         StorageLoader.initialized = true;
         this.complete();
         this.cleanup();
      }
      
      private function loadAssets() : *
      {
         var _loc1_:* = undefined;
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         Log.debug(this,"Loading assets");
         this.loader = BulkLoader.createUniqueNamedLoader(15);
         _loc1_ = null;
         _loc2_ = null;
         for each(_loc3_ in this.assetNames)
         {
            _loc1_ = "";
            _loc2_ = {"id":_loc3_};
            _loc1_ = _loc3_ + ".bin";
            _loc2_.type = "binary";
            this.loader.add(this.assetPath(_loc1_),_loc2_);
         }
         this.loader.addEventListener(Event.COMPLETE,this.onLoadedStats);
         this.loader.addEventListener(BulkLoader.ERROR,this.onError);
         this.loader.start();
      }
      
      private function unpackAsset(param1:*) : *
      {
         if(this.splash)
         {
            this.splash.status("Loading asset: " + param1);
         }
         var _loc2_:* = this.loader.getBinary(param1,true);
         this.s[param1] = _loc2_.length;
         var _loc3_:* = decodeJson(Zlib.decompress(_loc2_));
         _loc2_.clear();
         return _loc3_;
      }
      
      private function onError(param1:*) : *
      {
         Log.error(this,"Error occured:",param1);
         StorageLoader.initialized = false;
         dispatchEvent(new TaskEvent(TaskEvent.ERROR,param1));
         this.cleanup();
      }
      
      private function cleanup() : *
      {
         this.loader.removeEventListener(Event.COMPLETE,this.onLoadedStats);
         this.loader.removeEventListener(BulkLoader.ERROR,this.onError);
         this.loader.clear();
         this.loader = null;
         this.s = null;
         Log.debug(this,"Done loading assets");
         this.splash = null;
         this.listener = null;
      }
      
      public function start(param1:*) : *
      {
         this.splash = param1;
         this.loadAssets();
      }
      
      public function complete() : *
      {
         if(!this.splash)
         {
            return;
         }
         this.splash.status("Game asset succesfully loaded");
         var _loc1_:* = Zlib.compress(JSON.stringify(this.s));
         AppManager.getInstance().main.amf_manager.service("Analytics.libraries",[_loc1_],null);
         _loc1_.clear();
         dispatchEvent(new TaskEvent(TaskEvent.COMPLETE));
      }
   }
}
