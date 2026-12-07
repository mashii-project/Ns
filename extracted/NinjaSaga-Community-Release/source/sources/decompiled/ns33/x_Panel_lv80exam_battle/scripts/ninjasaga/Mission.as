package ninjasaga
{
   import com.utils.GF;
   import com.utils.Mixer;
   import com.utils.NumberUtil;
   import com.utils.Out;
   import flash.display.MovieClip;
   import ninjasaga.data.AMFData;
   import ninjasaga.data.BattleData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.DailyTaskData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.GameEvents;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.MissionData;
   import ninjasaga.data.RankData;
   import ninjasaga.data.Timeline;
   import ninjasaga.dbclass.DBCharacter;
   
   public final class Mission
   {
      
      public static var stateHash:String;
      
      private static var curEventData:Array;
      
      private static var mapMissoinDoc:MovieClip;
      
      private static var missionCompleteCb:Function;
      
      private static var _track:Boolean = true;
      
      public static var state:int = 0;
      
      public static var curMissionStep:uint = 0;
      
      public static var curMission:MovieClip = null;
      
      public static var curMissionID:String = null;
      
      private static var curEventStep:uint = 0;
      
      private static var isPause:Boolean = false;
      
      private static var enemiesArr:Array = new Array();
      
      private static var currentEnemyIndex:int = -1;
      
      public static var isSpecialActionOfEnemy:Boolean = false;
      
      public static var SelfEnemyHPMod:uint = 0;
      
      public static var SelfEnemyCPMod:uint = 0;
      
      public static var SelfEnemyispet:uint = 0;
      
      public static const EVT_TEXT:String = "text";
      
      public static const EVT_BATTLE:String = "battle";
      
      public static const EVT_BATTLE_BUTTON:String = "battle_button";
      
      public static const EVT_END:String = "end";
      
      public static const EVT_MC:String = "mc";
      
      public static const EVT_FINISH:String = "finish";
      
      public static const EVT_FAIL:String = "fail";
      
      public static const EVT_MAP_MISSION:String = "map_mission";
      
      public static const EVT_ENGAGE:String = "engage";
      
      public static const EVT_HIDE:String = "hide";
      
      public static const TYPE_NORMAL:String = "normal";
      
      public static const TYPE_MAP_MISSION:String = "map_mission";
      
      public static const TYPE_ENGAGE:String = "engage";
      
      private static const sjeArr:Array = ["msn205","msn227","msn206","msn229","msn207","msn231","msn208","msn233","msn209","msn235"];
      
      public function Mission()
      {
         super();
      }
      
      public static function getConstructor() : *
      {
         return Mission.prototype.constructor;
      }
      
      private static function checkMissionData() : void
      {
         var _loc1_:Object = null;
         if(curMissionID)
         {
            if(curMissionID == "msn0")
            {
               return;
            }
            _loc1_ = Main.MISSION_DATA[curMissionID];
            if(_loc1_)
            {
               if(String(_loc1_.swfName).replace("mission_") != curMissionID.replace("msn"))
               {
                  Out.error("Mission","Error >> " + Main.coreData.MISSION_DATA_ERROR);
                  Main.getMainChar().datafileHack = Main.coreData.MISSION_DATA_ERROR;
               }
            }
         }
      }
      
      public static function setMission(param1:String, param2:MovieClip) : void
      {
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         if(curMission != param2)
         {
            ++state;
            stateHash = Main.getHash(state + "_setMission_" + param2.toString() + "_" + stateHash);
            if(param1 != "msn0")
            {
               Main.tracking.trackStartAction(Main.tracking.SA_MISSION);
            }
            if(Data.EXAM_CHUNIN_ARR.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_CHUNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(Data.EXAM_JOUNIN_ARR.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_JOUNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(Data.EXAM_SENNIN_ARR.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SENNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(Data.EXAM_SENNIN_ARR_EASY.indexOf(param1) >= 0)
            {
               Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SENNIN,param1,Main.tracking.TRACK_EXAM_START);
            }
            if(sjeArr.indexOf(param1) >= 0)
            {
               _loc4_ = Central.main.getMainChar().getClassSkillListArr();
               if(_loc4_.length > 0)
               {
                  Central.main.oriClassSkill.push(_loc4_[0]);
                  Central.main.getMainChar().foreClearClassSkillListArr();
               }
            }
            _loc3_ = ["msn5","msn6","msn36"];
            if(_loc3_)
            {
               if(_loc3_.indexOf(param1) >= 0)
               {
                  Central.main.isShowMsnADs = true;
               }
            }
            curMissionStep = 0;
            curMission = param2;
            curMissionID = param1;
            curEventStep = 0;
            checkMissionData();
         }
      }
      
      public static function clearMission() : void
      {
         Mixer.getInstance().stopMusic();
         if(curMissionID != null)
         {
            if(isOnMapMission())
            {
               if(mapMissoinDoc)
               {
                  mapMissoinDoc.removeAllChild();
               }
            }
            switch(onMission())
            {
               case TYPE_ENGAGE:
                  Main.resetEngage();
            }
         }
         curMissionStep = 0;
         curMission = null;
         curMissionID = null;
         curEventStep = 0;
         if(Central.main.MISSION_ENGAGE_BG != MissionData.ENGAGE_BG)
         {
            Central.main.MISSION_ENGAGE_RESET = true;
         }
         Central.main.MISSION_ENGAGE_BG = MissionData.ENGAGE_BG;
         isSpecialActionOfEnemy = false;
         state = 0;
      }
      
      public static function pause() : void
      {
         isPause = true;
      }
      
      public static function resume() : void
      {
         isPause = false;
      }
      
      public static function start() : void
      {
         if(curMission != null && !isPause)
         {
            Main.disableMenu();
            Main.invisibleMapSideBtn();
            dispatchGameEvent();
         }
      }
      
      public static function dispatchGameEvent(param1:String = null) : Boolean
      {
         if(curMission != null)
         {
            setEventData(curMission.getData(curMissionStep,param1));
            if(curEventData != null)
            {
               return true;
            }
         }
         return false;
      }
      
      public static function setEventData(param1:Array, param2:uint = 1) : void
      {
         var _loc3_:String = null;
         curEventData = param1;
         if(curEventData != null)
         {
            if(curMissionStep == 0 && state == 1)
            {
               ++state;
               stateHash = Main.getHash(state + "_setEventData_" + stateHash);
            }
            curMissionStep += param2;
            curEventStep = 0;
            switch(curEventData[curEventStep].type)
            {
               case EVT_TEXT:
                  Main.showDialogue(curEventData,curEventStep);
                  break;
               case EVT_MC:
                  playCinematics();
                  break;
               case EVT_BATTLE:
                  if(curEventData[curEventStep].enemySelf)
                  {
                     SelfEnemyHPMod = curEventData[curEventStep].enemySelf[0].hpmod;
                     SelfEnemyCPMod = curEventData[curEventStep].enemySelf[0].cpmod;
                     SelfEnemyispet = curEventData[curEventStep].enemySelf[0].ispet;
                     Central.main.showAmfLoading();
                     _loc3_ = String(Central.main.getMainChar().getCharacterId());
                     Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),_loc3_,true],gotCharacterProfile);
                  }
                  else
                  {
                     trace("curEventStep>>>>>>>>" + curEventStep);
                     trace("curEventData[curEventStep]>>>>>>>>" + curEventData[curEventStep]);
                     trace("curEventData[curEventStep].enemies>>>>>>>" + curEventData[curEventStep].enemies);
                     Main.setEnemy(curEventData[curEventStep].enemies);
                  }
                  break;
               case EVT_BATTLE_BUTTON:
                  --curMissionStep;
                  Battle.enableButtons(curEventData[curEventStep].buttonArr);
                  break;
               case EVT_MAP_MISSION:
                  if(curMission.mapType == MissionData.MAP_TYPE_MULTIPLE)
                  {
                     setMapMissionEnemies(Mission.curMission.getEnemiesOnMap());
                  }
                  else
                  {
                     setMapMissionEnemies(curEventData[curEventStep].enemies);
                  }
                  Main.initMapMission();
                  break;
               case EVT_ENGAGE:
                  Main.initEngage();
                  break;
               case EVT_FAIL:
                  failMission();
                  break;
               case EVT_FINISH:
                  completeMission();
                  break;
               case EVT_HIDE:
            }
         }
      }
      
      private static function nextStep() : void
      {
         var _loc1_:String = null;
         if(curMission != null)
         {
            ++curEventStep;
            if(curEventData[curEventStep] == null)
            {
               Main.gotoMap();
               return;
            }
            switch(curEventData[curEventStep].type)
            {
               case EVT_TEXT:
                  Main.showDialogue(curEventData,curEventStep);
                  break;
               case EVT_MC:
                  playCinematics();
                  break;
               case EVT_BATTLE:
                  if(curEventData[curEventStep].enemySelf)
                  {
                     SelfEnemyHPMod = curEventData[curEventStep].enemySelf[0].hpmod;
                     SelfEnemyCPMod = curEventData[curEventStep].enemySelf[0].cpmod;
                     SelfEnemyispet = curEventData[curEventStep].enemySelf[0].ispet;
                     Central.main.showAmfLoading();
                     _loc1_ = String(Central.main.getMainChar().getCharacterId());
                     Main.amfClient.service("CharacterDAO.getCharacterProfileById",[Account.getAccountSessionKey(),_loc1_],gotCharacterProfile);
                  }
                  else
                  {
                     Main.setEnemy(curEventData[curEventStep].enemies);
                  }
                  break;
               case EVT_MAP_MISSION:
                  if(curMission.mapType != MissionData.MAP_TYPE_MULTIPLE)
                  {
                     setMapMissionEnemies(curEventData[curEventStep].enemies);
                  }
                  else
                  {
                     setMapMissionEnemies(Mission.curMission.getEnemiesOnMap());
                  }
                  Main.initMapMission();
                  break;
               case EVT_ENGAGE:
                  Main.initEngage();
                  break;
               case EVT_END:
                  if(curEventData[curEventStep].fn != null)
                  {
                     curEventData[curEventStep].fn();
                  }
                  break;
               case EVT_FINISH:
                  completeMission();
                  break;
               case EVT_FAIL:
                  failMission();
                  break;
               case EVT_HIDE:
            }
         }
      }
      
      public static function gotCharacterProfile(param1:Object) : void
      {
         if(String(param1.status) == AMFData.STATUS_ERROR)
         {
            Central.main.onError(String(param1.error));
            return;
         }
         Central.main.hideAmfLoading();
         var _loc2_:DBCharacter = Central.main.dataParser.parseRawCharacter(param1.result,true);
         var _loc3_:Object = param1.pet_data as Object;
         var _loc4_:Object = {};
         _loc2_.character_id = int(1);
         _loc2_.character_hp *= SelfEnemyHPMod;
         _loc2_.character_cp *= SelfEnemyCPMod;
         _loc2_.character_max_hp *= SelfEnemyHPMod;
         _loc2_.character_max_cp *= SelfEnemyCPMod;
         if(SelfEnemyispet == 1)
         {
            _loc3_.id = int(1);
            _loc4_.petData = _loc3_;
         }
         _loc4_.dbChar = _loc2_;
         Central.battle.subType = BattleData.SUBTYPE_NORMAL;
         Central.main.initChallenge([_loc4_]);
      }
      
      public static function prevMissionStep() : void
      {
         --curMissionStep;
      }
      
      public static function dialogueFinish(param1:uint) : void
      {
         if(curMission != null)
         {
            curEventStep = param1;
            nextStep();
         }
      }
      
      public static function getMovieClip(param1:String) : MovieClip
      {
         var _loc2_:MovieClip = null;
         if(curMission != null)
         {
            _loc2_ = GF.getAsset(curMission,param1);
            if(_loc2_ != null)
            {
               return _loc2_;
            }
         }
         return new MovieClip();
      }
      
      public static function getCloseup() : MovieClip
      {
         var _loc1_:MovieClip = null;
         if(curMission != null)
         {
            _loc1_ = curMission.getAsset("closeup");
            if(_loc1_ != null)
            {
               return _loc1_;
            }
         }
         return new MovieClip();
      }
      
      public static function onMission() : String
      {
         if(curMission)
         {
            return curMission.type;
         }
         return null;
      }
      
      public static function getMapMissionType() : uint
      {
         if(curMission)
         {
            return curMission.mapType;
         }
         return 0;
      }
      
      public static function setMapMissionEnemies(param1:Array) : void
      {
         if(curMission != null)
         {
            enemiesArr = param1;
         }
      }
      
      public static function getMapMissionEnemies() : Array
      {
         if(curMission != null)
         {
            return enemiesArr;
         }
         return [];
      }
      
      public static function getSetting() : Object
      {
         if(curMission.getSetting != null)
         {
            return curMission.getSetting();
         }
         return {};
      }
      
      public static function isOnMapMission() : Boolean
      {
         if(curMission != null)
         {
            if(curMission.type != null)
            {
               return curMission.type == TYPE_MAP_MISSION ? true : false;
            }
         }
         return false;
      }
      
      public static function setCurrentEnemy(param1:uint) : void
      {
         currentEnemyIndex = param1;
      }
      
      public static function getCurrentEnemy() : int
      {
         return currentEnemyIndex;
      }
      
      public static function setMapMission(param1:MovieClip) : void
      {
         mapMissoinDoc = param1;
      }
      
      public static function getMapMissionExit() : MovieClip
      {
         if(getMapMissionType() == MissionData.MAP_TYPE_MULTIPLE)
         {
            return getCurrentMap()["exitMc"];
         }
         return mapMissoinDoc["exitMc"];
      }
      
      public static function mapMissionFinish() : void
      {
         if(dispatchGameEvent(GameEvents.MAP_MISSION_FINISH))
         {
            return;
         }
         Main.gotoMap();
      }
      
      public static function getCurrentMap() : MovieClip
      {
         if(curMission != null && getMapMissionType() == MissionData.MAP_TYPE_MULTIPLE)
         {
            return curMission.currentMap;
         }
         return null;
      }
      
      public static function hitMapMissionLink(param1:uint) : void
      {
         var _loc2_:Object = null;
         var _loc3_:MovieClip = null;
         if(curMission)
         {
            if(curMission.id == "msn133")
            {
               if(param1 == 0)
               {
                  if(curMission.Counter + 1 < curMission.MapIndex)
                  {
                     Central.main.showInfo(Central.main.langLib.get(571));
                     _loc2_ = getSetting();
                     _loc3_ = Central.main.getMainChar().getSwf();
                     _loc3_.x = _loc2_.charPos.x;
                     _loc3_.y = _loc2_.charPos.y;
                     _loc3_.scaleX = _loc2_.scale * _loc2_.charDir;
                     _loc3_.scaleY = _loc2_.scale;
                     return;
                  }
               }
            }
            curMission.gotoNextMap(param1);
            setMapMissionEnemies(curMission.getEnemiesOnMap());
            Main.loadMapEnemies();
         }
      }
      
      public static function reshowMap() : void
      {
         mapMissoinDoc.reshow();
      }
      
      public static function hitMapObject(param1:String) : Boolean
      {
         if(curMission)
         {
            return curMission.hitMapObject(param1);
         }
         return false;
      }
      
      public static function playCinematics() : void
      {
         var mc:MovieClip = null;
         try
         {
            mc = GF.getAsset(curMission,curEventData[curEventStep].name);
            if(curEventData[curEventStep].fn != null)
            {
               curMission[curEventData[curEventStep].fn](mc);
            }
            curMission.initCinematics(mc);
         }
         catch(e:Error)
         {
            Out.debug("Mission","playCinematics Error");
            Out.error("Mission","playCinematics :: Step 1 :: " + e.getStackTrace());
            Main.submitLogDump();
         }
         Main.playCinematics(mc);
      }
      
      public static function finishCinematics() : void
      {
         if(curMissionID != null)
         {
         }
         Main.removeMC();
         nextStep();
      }
      
      public static function engageEnemy() : void
      {
         var _loc1_:Array = curMission.enemies;
         Out.debug("Mission","engageEnemy :: enemies.length " + _loc1_.length);
         Main.setEnemy(_loc1_);
      }
      
      public static function engageGoal() : void
      {
         Out.debug("Mission","engageGoal");
         Main.gotoMap();
      }
      
      public static function get minEngageNum() : uint
      {
         return curMission.minEngageNum;
      }
      
      public static function get maxEngageNum() : uint
      {
         return curMission.maxEngageNum;
      }
      
      public static function get engageHitChance() : Number
      {
         return curMission.engageHitChance;
      }
      
      public static function get checkPointNum() : uint
      {
         return curMission.checkPointNum;
      }
      
      public static function set engageHitChance(param1:Number) : void
      {
         curMission.engageHitChance = param1;
      }
      
      public static function set checkPointNum(param1:uint) : void
      {
         curMission.checkPointNum = param1;
      }
      
      public static function completeMission() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:* = undefined;
         var _loc3_:Object = null;
         Out.debug("Mission","completeMission :: curMissionID " + curMissionID);
         ++state;
         stateHash = Main.getHash(state + "_completeMission_" + stateHash);
         var _loc4_:Object = Main.MISSION_DATA[curMissionID];
         var _loc5_:Character = Main.getMainChar();
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Array = [];
         var _loc9_:int = int(_loc4_.gold);
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:Array = Central.main.partyMembers;
         if(_loc12_)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc12_.length)
            {
               _loc2_ = _loc12_[_loc1_];
               _loc2_.isDead = false;
               _loc2_.updateHP(_loc2_.maxHP);
               _loc1_++;
            }
         }
         Main.tracking.trackMission(_loc4_);
         var _loc13_:Boolean = false;
         if(Data.EXAM_CHUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_CHUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            _loc13_ = true;
         }
         if(Data.EXAM_JOUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            _loc13_ = true;
         }
         if(Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            Central.main.getMainChar().foreClearClassSkillListArr();
            _loc13_ = true;
            if(Central.main.oriClassSkill.length > 0)
            {
               Central.main.getMainChar().setClassSkillListArr(Central.main.oriClassSkill[0]);
               Central.main.getMainChar().setSkillList(Central.main.oriClassSkill);
            }
         }
         if(Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            Central.main.getMainChar().foreClearClassSkillListArr();
            _loc13_ = true;
            if(Central.main.oriClassSkill.length > 0)
            {
               Central.main.getMainChar().setClassSkillListArr(Central.main.oriClassSkill[0]);
               Central.main.getMainChar().setSkillList(Central.main.oriClassSkill);
            }
         }
         if(Data.EXAM_SENNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            _loc13_ = true;
         }
         if(Data.EXAM_SENNIN_ARR_EASY.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_SUCCESS);
            _loc13_ = true;
         }
         if(_loc13_)
         {
            _loc3_ = _loc5_.checkMissionRecord(curMissionID);
            Main.tracking.trackExamTry(curMissionID,int(_loc3_.fail));
            _loc13_ = false;
            _loc3_ = {};
         }
         if(Central.main.Features.FEATURE_DOUBLE_GOLD)
         {
            _loc9_ *= 2;
         }
         if(_loc5_.getData(DBCharacterData.RANK) >= RankData.CHUNIN)
         {
            _loc6_ = Formula.calcXpPenalty(_loc5_.getLevel() - int(_loc4_.level),_loc4_.xp);
         }
         else
         {
            _loc6_ = int(_loc4_.xp);
         }
         if(Central.main.Features.FEATURE_DOUBLE_XP)
         {
            switch(curMissionID)
            {
               case "msn0":
               case "msn46":
               case "msn54":
               case "msn105":
               case "msn106":
               case "msn107":
                  break;
               default:
                  if(_loc5_.getData(DBCharacterData.RANK) >= RankData.CHUNIN)
                  {
                     _loc6_ = Math.round(Formula.calcXpPenalty(_loc5_.getLevel() - int(_loc4_.level),_loc4_.xp) * 2);
                  }
                  else
                  {
                     _loc6_ = Math.round(int(_loc4_.xp) * 2);
                  }
            }
         }
         if(Central.main.getMainChar().getWeapon() == "wpn164")
         {
            _loc7_ = 50;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn301")
         {
            _loc7_ = 30;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn302")
         {
            _loc7_ = 60;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn303")
         {
            _loc7_ = 120;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn304")
         {
            _loc10_ = 400;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn305")
         {
            _loc7_ = 60;
            _loc10_ = 200;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn306")
         {
            _loc7_ = 240;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn307")
         {
            _loc10_ = 600;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn308")
         {
            _loc7_ = 120;
            _loc10_ = 300;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn795")
         {
            _loc7_ += 80;
         }
         if(Central.main.getMainChar().getWeapon() == "wpn949")
         {
            _loc10_ += 825;
         }
         if(Central.main.getMainChar().getBackItem() == "back127")
         {
            _loc7_ += 100;
         }
         if(Central.main.getMainChar().getBackItem() == "back346")
         {
            _loc10_ += 300;
         }
         if(Central.main.getMainChar().getBackItem() == "back347")
         {
            _loc7_ += 200;
         }
         var _loc14_:Number = 1;
         if(Central.main.getMainChar().getBackItem() == "back431")
         {
            _loc14_ = 2;
         }
         if(Central.main.getMainChar().getBackItem() == "back459" && Central.main.getMainChar().getLevel() >= 1 && Central.main.getMainChar().getLevel() <= 10)
         {
            _loc7_ = _loc6_;
         }
         if(Central.main.getMainChar().getBackItem() == "back460" && Central.main.getMainChar().getLevel() >= 11 && Central.main.getMainChar().getLevel() <= 20)
         {
            _loc7_ = _loc6_;
         }
         if(Central.main.getMainChar().getBackItem() == "back461" && Central.main.getMainChar().getLevel() >= 1 && Central.main.getMainChar().getLevel() <= 20)
         {
            _loc7_ = _loc6_;
         }
         var _loc15_:Boolean = _loc5_.updateXP(_loc6_ + _loc7_);
         updateDailyTask(DailyTaskData.TYPE_MISSION,1);
         _loc5_.saveGold(_loc9_ + _loc10_);
         _loc11_ = int(_loc4_.tp);
         _loc11_ = _loc11_ * _loc14_;
         if(Central.main.Features.FEATURE_DOUBLE_TP)
         {
            _loc11_ *= 2;
         }
         _loc5_.saveTP(_loc11_);
         _loc5_.addMissionRecord(curMissionID,"success");
         Main.getMainChar().updateDB(_loc6_ + _loc7_,_loc9_ + _loc10_,[],curMissionID,0,Mission,stateHash);
         Main.achievement.updateCharStat(Main.achievementData.MISSION_COMPLETED);
         Main.achievement.checkSpecialAchievement(Main.achievementData.SPECIFIC_MISSION_COMPLETED);
         if(_loc4_.special)
         {
            Main.achievement.updateCharStat(Main.achievementData.SPECIAL_MISSION_COMPLETED);
         }
         if(_loc4_.daily)
         {
            Main.achievement.updateCharStat(Main.achievementData.DAILY_MISSION_COMPLETED);
         }
         if(curMission.keepParty == false)
         {
            Main.removePartyNpc();
            Main.partyMembers = null;
            Main.emptyRecruitedFriends();
         }
         clearMission();
         Battle.setBattleBg();
         Main.updateMenu();
         Main.gotoMap();
         Main.showMissionComplete(_loc4_,_loc15_);
         Main.showAds = true;
      }
      
      public static function failMission() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Boolean = false;
         if(Data.EXAM_CHUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_CHUNIN,curMissionID,Main.tracking.TRACK_EXAM_FAIL);
            _loc2_ = true;
         }
         if(Data.EXAM_JOUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_FAIL);
            _loc2_ = true;
         }
         if(Data.EXAM_SPECIAL_JOUNIN_ARR.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_FAIL);
            Central.main.getMainChar().foreClearClassSkillListArr();
            _loc2_ = true;
            if(Central.main.oriClassSkill.length > 0)
            {
               Central.main.getMainChar().setClassSkillListArr(Central.main.oriClassSkill[0]);
               Central.main.getMainChar().setSkillList(Central.main.oriClassSkill);
            }
         }
         if(Data.EXAM_SPECIAL_JOUNIN_ARR_EASY.indexOf(curMissionID) >= 0)
         {
            Main.tracking.trackExam(Main.tracking.TRACK_EXAM_SPECIAL_JOUNIN,curMissionID,Main.tracking.TRACK_EXAM_FAIL);
            Central.main.getMainChar().foreClearClassSkillListArr();
            _loc2_ = true;
            if(Central.main.oriClassSkill.length > 0)
            {
               Central.main.getMainChar().setClassSkillListArr(Central.main.oriClassSkill[0]);
               Central.main.getMainChar().setSkillList(Central.main.oriClassSkill);
            }
         }
         if(_loc2_)
         {
            _loc1_ = getSetting();
            if(_loc1_ != null)
            {
               if(_loc1_.curStage != null)
               {
                  Central.main.tracking.trackExamPart(Central.mission.curMissionID,_loc1_.curStage,Central.main.tracking.TRACK_FAIL);
               }
            }
            _loc2_ = false;
            _loc1_ = {};
         }
         Main.getMainChar().addMissionRecord(curMissionID,"fail");
         Main.getMainChar().updateDB(0,0,[],curMissionID,1,Mission);
         clearMission();
         Main.showInfo(Central.main.langLib.get(410));
         Main.gotoMap();
         Main.achievement.updateCharStat(Main.achievementData.MISSION_FAILED);
         Main.showDeadPopup();
      }
      
      public static function killMapEnemy() : void
      {
         if(curMission)
         {
            if(enemiesArr == null)
            {
               return;
            }
            if(enemiesArr[currentEnemyIndex] == null)
            {
               return;
            }
            enemiesArr[currentEnemyIndex].died = true;
            if(getMapMissionType() == MissionData.MAP_TYPE_MULTIPLE)
            {
               curMission.enemiesKilled();
            }
         }
      }
      
      public static function getDailyTask(param1:* = true) : Boolean
      {
         var _loc2_:Object = null;
         if(Main.getMainChar().getLevel() >= 20 && checkDailyTaskStatus() == 1)
         {
            _loc2_ = Main.getMainChar().getInventory(InventoryData.TYPE_DAILY_TASK);
            if(_loc2_.type == DailyTaskData.TYPE_XP)
            {
               Main.getMainChar().clearInventory(InventoryData.TYPE_DAILY_TASK);
            }
         }
         if((checkDailyTaskStatus() == 0 || checkDailyTaskStatus() == -1) && Main.getMainChar().getLevel() >= 3)
         {
            _loc2_ = getRandomDailyTask();
            Main.getMainChar().setInventory(InventoryData.TYPE_DAILY_TASK,_loc2_);
            Main.updateMapSideBtn();
            if(param1)
            {
               Main.showDailyTask();
               return true;
            }
            return false;
         }
         return false;
      }
      
      private static function getRandomDailyTask() : Object
      {
         var _loc1_:Object = {};
         var _loc2_:int = Math.ceil(NumberUtil.randomNumber(0,3.999));
         while(Main.getMainChar().getLevel() >= 15 && _loc2_ == 1)
         {
            _loc2_ = Math.ceil(NumberUtil.randomNumber(0,3.999));
         }
         _loc1_.completeTime = 0;
         _loc1_.amount = 0;
         switch(_loc2_)
         {
            case 0:
               _loc1_.type = DailyTaskData.TYPE_CHALLENGE;
               _loc1_.total = Main.getMainChar().getLevel();
               if(_loc1_.total < 2)
               {
                  _loc1_.total = 2;
               }
               if(_loc1_.total > 5)
               {
                  _loc1_.total = 5;
               }
               break;
            case 1:
               _loc1_.type = DailyTaskData.TYPE_XP;
               _loc1_.total = Main.getMainChar().getLevel() * 20;
               if(_loc1_.total > 400)
               {
                  _loc1_.total = 400;
               }
               break;
            case 2:
               _loc1_.type = DailyTaskData.TYPE_RECRUIT;
               _loc1_.total = Main.getMainChar().getLevel();
               if(_loc1_.total < 2)
               {
                  _loc1_.total = 2;
               }
               if(_loc1_.total > 6)
               {
                  _loc1_.total = 6;
               }
               break;
            default:
               _loc1_.type = DailyTaskData.TYPE_MISSION;
               _loc1_.total = Main.getMainChar().getLevel();
               if(_loc1_.total < 2)
               {
                  _loc1_.total = 2;
               }
               if(_loc1_.total > 4)
               {
                  _loc1_.total = 4;
               }
         }
         return _loc1_;
      }
      
      public static function updateDailyTask(param1:String, param2:int) : void
      {
         var _loc3_:Object = Main.getMainChar().getInventory(InventoryData.TYPE_DAILY_TASK);
         if(_loc3_ != null)
         {
            if(_loc3_.completeTime == 0)
            {
               if(_loc3_.type == param1)
               {
                  _loc3_.amount += param2;
                  if(_loc3_.amount > _loc3_.total)
                  {
                     _loc3_.amount = _loc3_.total;
                  }
                  Main.getMainChar().setInventory(InventoryData.TYPE_DAILY_TASK,_loc3_);
                  if(Main.checkGameStatus() == Timeline.MAP)
                  {
                     Main.updateMapSideBtn();
                  }
                  Main.getMainChar().updateDailyTask(_loc3_);
               }
            }
         }
      }
      
      public static function checkDailyTaskStatus() : int
      {
         var _loc1_:Object = Main.getMainChar().getInventory(InventoryData.TYPE_DAILY_TASK);
         if(_loc1_ == null)
         {
            return 0;
         }
         if(_loc1_.completeTime == 0 && _loc1_.amount < _loc1_.total)
         {
            return 1;
         }
         if(_loc1_.completeTime == 0 && _loc1_.amount == _loc1_.total)
         {
            return 2;
         }
         if(_loc1_.completeTime > 0)
         {
            return -2;
         }
         return -9;
      }
      
      public static function finishDailyTask() : void
      {
         var _loc1_:Object = Main.getMainChar().getInventory(InventoryData.TYPE_DAILY_TASK);
         _loc1_.completeTime = Main.serverTime;
         Main.getMainChar().setInventory(InventoryData.TYPE_DAILY_TASK,_loc1_);
      }
   }
}

