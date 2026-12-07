package ninjasaga.base
{
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.utils.getDefinitionByName;
   import ninjasaga.data.MissionData;
   
   public class MissionBase extends MovieClip
   {
      
      protected const charPos:Point = new Point(90,300);
      
      protected var setting:Object;
      
      protected var _rewards:Object = {};
      
      protected var _failData:Array = [{"type":MissionData.EVT_FAIL}];
      
      public var _minEngageNum:uint = 3;
      
      public var _maxEngageNum:uint = 5;
      
      public var engageHitChance:Number = 0.33;
      
      public var checkPointNum:uint = 3;
      
      protected var _currentMapIndex:uint = 1;
      
      protected var _currentMap:MovieClip;
      
      public var mapType:uint = 0;
      
      protected var mapData:Object = {};
      
      protected var mapEnemies:Object = {};
      
      public var keepParty:Boolean = false;
      
      public var singleBattle:Boolean = false;
      
      public function MissionBase()
      {
         super();
         this.initData();
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      protected function initData() : void
      {
      }
      
      public function getSetting() : Object
      {
         return this.setting;
      }
      
      public function get rewards() : Object
      {
         return this._rewards;
      }
      
      public function get minEngageNum() : uint
      {
         return this._minEngageNum;
      }
      
      public function get maxEngageNum() : uint
      {
         return this._maxEngageNum;
      }
      
      public function set minEngageNum(data:uint) : void
      {
         this._minEngageNum = data;
      }
      
      public function set maxEngageNum(data:uint) : void
      {
         this._maxEngageNum = data;
      }
      
      public function get currentMap() : MovieClip
      {
         if(this._currentMap == null)
         {
            this._currentMap = this.getAsset("Map_" + String(this._currentMapIndex));
         }
         this.initCurrentMap();
         return this._currentMap;
      }
      
      public function clearCurrentMap() : void
      {
         this._currentMap = null;
      }
      
      public function gotoNextMap(index:uint) : void
      {
         var linkName:String = this._currentMap["linkAreaMc"].getChildAt(index).name;
         var mapData:Object = this.mapData["map_" + String(this._currentMapIndex)][linkName];
         this._currentMapIndex = mapData.map;
         this.setting.charPos = new Point(mapData.x,mapData.y);
         this._currentMap = this.getAsset("Map_" + String(this._currentMapIndex));
      }
      
      public function initCurrentMap() : void
      {
      }
      
      public function getEnemiesOnMap() : Array
      {
         var enemyArr:Array = this.mapEnemies["map_" + String(this._currentMapIndex)];
         if(enemyArr == null)
         {
            return [];
         }
         return enemyArr;
      }
      
      public function hitMapObject(name:String) : Boolean
      {
         return false;
      }
      
      public function enemiesKilled() : void
      {
      }
      
      public function initCinematics(mc:MovieClip) : void
      {
      }
      
      public function getAsset(str:String) : MovieClip
      {
         var c:Class = null;
         try
         {
            c = Class(getDefinitionByName(str));
         }
         catch(e:Error)
         {
            Out.error(this,e.message);
         }
         if(c != null)
         {
            return new c();
         }
         return new MovieClip();
      }
   }
}

