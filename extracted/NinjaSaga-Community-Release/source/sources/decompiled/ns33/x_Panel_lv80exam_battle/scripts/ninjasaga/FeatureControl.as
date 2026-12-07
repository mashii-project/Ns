package ninjasaga
{
   import ninjasaga.data.AppData;
   import ninjasaga.data.Data;
   
   public class FeatureControl
   {
      
      private const LOCAL_TYPE:String = AppData.FB;
      
      private var usedAppType:String;
      
      public var LV_RANGE_01_20:Boolean = false;
      
      public var LV_RANGE_21_40:Boolean = false;
      
      public var LV_RANGE_41_60:Boolean = false;
      
      public var LV_RANGE_61_80:Boolean = false;
      
      public var THEME_THANKSGIVING:Boolean = false;
      
      public var EVENT_RR_EXAM_PROMOTE:Boolean = false;
      
      public var EVENT_RR_DRAGON_BOAT:Boolean = false;
      
      public var EVENT_RR_PROMOTE_EVENT:Boolean = false;
      
      public var EVENT_VDAY2012_EVENT:Boolean = false;
      
      public var EVENT_MOTHERDAY2012_EVENT:Boolean = false;
      
      public var EVENT_FATHERDAY2012_EVENT:Boolean = false;
      
      public var EVENT_15M_PROMOTION_EVENT:Boolean = false;
      
      public var EVENT_VDAY2012_PACKAGE:Boolean = false;
      
      public var EVENT_VDAY2012_PAY_PET:Boolean = false;
      
      public var THEME_CHRISMAS:Boolean = false;
      
      public var EVENT_NEW_YEAR:Boolean = false;
      
      public var THEME_CNY:Boolean = false;
      
      public var EVENT_HALLOWEEN_PREMIUM:Boolean = false;
      
      public var EVENT_HALLOWEEN_PACKAGE:Boolean = false;
      
      public var EVENT_HALLOWEEN_EVENT:Boolean = false;
      
      public var EVENT_HALLOWEEN_PAY_PET:Boolean = false;
      
      public var EVENT_MINIK_PROMOTION:Boolean = false;
      
      public var EVENT_MINIK_XMAS_DAILY:Boolean = false;
      
      public var EVENT_MOL_CODE:Boolean = false;
      
      public var EVENT_PAYMENT_SKILL:Boolean = false;
      
      public var EVENT_EASTER_2012:Boolean = false;
      
      public var EVENT_HALLOWEEN_2012:Boolean = false;
      
      public var EVENT_THANKSGIVING_2012:Boolean = false;
      
      public var EXAM_CHUNIN:Boolean = false;
      
      public var EXAM_JOUNIN:Boolean = false;
      
      public var EXAM_S_JOUNIN:Boolean = false;
      
      public var EXAM_CHUNIN_PANEL:Boolean = false;
      
      public var EXAM_JOUNIN_PANEL:Boolean = false;
      
      public var EXAM_S_JOUNIN_PANEL:Boolean = false;
      
      public var EXAM_TUTOR_PANEL:Boolean = false;
      
      public var FEATURE_PET_LEARN_SKILL_BY_TOKEN:Boolean = false;
      
      public var FEATURE_ROULETTE:Boolean = false;
      
      public var FEATURE_DAILY_TASK:Boolean = false;
      
      public var FEATURE_DAILY_TASK_2:Boolean = false;
      
      public var FEATURE_GIFT:Boolean = false;
      
      public var FEATURE_INVITE_REWARD:Boolean = false;
      
      public var FEATURE_ACHIEVEMENT:Boolean = false;
      
      public var FEATURE_MAIL:Boolean = false;
      
      public var FEATURE_EMBLEM_DAILY_GIFT:Boolean = false;
      
      public var FEATURE_DAILY_LOGIN:Boolean = false;
      
      public var FEATURE_DAILY_SCRATCH:Boolean = false;
      
      public var FEATURE_PVP:Boolean = false;
      
      public var FEATURE_NINJA_CHALLENGE:Boolean = false;
      
      public var FEATURE_CLAN:Boolean = false;
      
      public var FEATURE_TALENT:Boolean = false;
      
      public var FEATURE_ESSENCE:Boolean = false;
      
      public var FEATURE_ESSENCE_ITEM500:Boolean = false;
      
      public var FEATURE_MATERIAL:Boolean = false;
      
      public var FEATURE_REQUEST:Boolean = false;
      
      public var FEATURE_EXPIRY_ITEM:Boolean = false;
      
      public var FEATURE_SHOPPACKAGE:Boolean = false;
      
      public var FEATURE_INVITE_INSTANT_REWRAD:Boolean = false;
      
      public var FEATURE_NEW_CHAR_DAILY_REWARDS:Boolean = false;
      
      public var FEATURE_FD_KUNAI_CURRENCY:Boolean = false;
      
      public var FEATURE_PAYMENT_PACKAGE:Boolean = false;
      
      public var FEATURE_FREE_PROMOTE:Boolean = false;
      
      public var MISSION_GRADE_A:Boolean = false;
      
      public var FEATURE_DAILY_LUCK_DRAW:Boolean = false;
      
      public var FEATURE_DOUBLE_GOLD:Boolean = false;
      
      public var FEATURE_DOUBLE_XP:Boolean = false;
      
      public var FEATURE_HALF_TRAIN_TIME:Boolean = false;
      
      public var FEATURE_SKILL_HALF_GOLD:Boolean = false;
      
      public var FEATURE_SHOP_HALF_TOKEN:Boolean = false;
      
      public var FEATURE_SHOP_HALF_GOLD:Boolean = false;
      
      public var FEATURE_DOUBLE_TP:Boolean = false;
      
      public var FEATURE_PET_HALF_TRAIN_TIME:Boolean = false;
      
      public var FEATURE_TOKEN_DISCOUNT:Boolean = false;
      
      public var FEATURE_HUNTING_BOSS_EXTRA_MATERIAL:Boolean = false;
      
      public var FEATURE_BLACKSMITH:Boolean = false;
      
      public var FEATURE_RESET_SKILL:Boolean = false;
      
      public var FEATURE_RESET_TALENT:Boolean = false;
      
      public var FEATURE_RENAME_CHAR:Boolean = false;
      
      public var FEATURE_BLOODLINE:Boolean = false;
      
      public var FEATURE_SENJUTSU:Boolean = false;
      
      public var FEATURE_UPGRADE_SKILL:Boolean = false;
      
      public var FEATURE_TRAIN_TIME_INSTANCE:Boolean = false;
      
      public var PANEL_RECRUIT_FRIEND_1:Boolean = false;
      
      public var PANEL_RECRUIT_FRIEND_2:Boolean = false;
      
      public var PANEL_VISIT_FRIEND_1:Boolean = false;
      
      public var PANEL_VISIT_FRIEND_2:Boolean = false;
      
      public var PANEL_MISSION_1:Boolean = false;
      
      public var PANEL_MISSION_2:Boolean = false;
      
      public var PANEL_CHALLENGE_FD_1:Boolean = false;
      
      public var PANEL_CHALLENGE_FD_2:Boolean = false;
      
      public var PANEL_HUNTING_HOUSE_2:Boolean = false;
      
      public var PANEL_TUTORIAL_2:Boolean = false;
      
      public var PANEL_GIFT_BAG_2:Boolean = false;
      
      public var PANEL_DAILY_WALLFEED:Boolean = false;
      
      public var PANEL_INVITE_CHALLENGE:Boolean = false;
      
      public var FEATURE_PAYMENT_CENTRALIZE:Boolean = false;
      
      public var FEATURE_LEVEL_CONTROL:Boolean = false;
      
      public var disableList:Object = new Object();
      
      public var disableMission:Array = new Array();
      
      public var disableSkill:Array = new Array();
      
      public var disableWeapon:Array = new Array();
      
      public var disableBackItem:Array = new Array();
      
      public var disableItem:Array = new Array();
      
      public var disableBodySet:Array = new Array();
      
      public var disableBloodline:Array = new Array();
      
      public function FeatureControl()
      {
         super();
         this.disableList.missions = [];
         this.disableList.skills = [];
         this.disableList.weapons = [];
         this.disableList.backItems = [];
         this.disableList.items = [];
         this.disableList.bodySets = [];
         this.disableList.bloodlines = [];
      }
      
      public function checkFeatureControl(param1:String = null) : void
      {
         if(param1)
         {
            this.usedAppType = param1;
         }
         else if(this.isLocal())
         {
            this.usedAppType = this.LOCAL_TYPE;
         }
         else
         {
            this.usedAppType = AppData.type;
         }
         this.checkTheme();
         this.checkLvRange();
         this.checkEvent();
         this.checkExam();
         this.checkFeature();
         this.checkOthers();
      }
      
      public function setFeatureControl() : void
      {
         this.runLvRangeBlock();
         this.runExtraBlock();
      }
      
      private function checkTheme() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
            case AppData.YM:
            case AppData.RR:
         }
      }
      
      private function checkLvRange() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               this.LV_RANGE_01_20 = true;
               this.LV_RANGE_21_40 = true;
               this.LV_RANGE_41_60 = true;
               this.LV_RANGE_61_80 = true;
               break;
            case AppData.YM:
               this.LV_RANGE_01_20 = true;
               this.LV_RANGE_21_40 = true;
               this.LV_RANGE_41_60 = true;
               this.LV_RANGE_61_80 = false;
               break;
            case AppData.RR:
               this.LV_RANGE_01_20 = true;
               this.LV_RANGE_21_40 = true;
               this.LV_RANGE_41_60 = true;
               this.LV_RANGE_61_80 = false;
               break;
            default:
               this.LV_RANGE_01_20 = true;
               this.LV_RANGE_21_40 = true;
               this.LV_RANGE_41_60 = true;
               this.LV_RANGE_61_80 = true;
         }
      }
      
      private function checkEvent() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               this.EVENT_HALLOWEEN_PREMIUM = true;
               this.EVENT_HALLOWEEN_PACKAGE = true;
               this.EVENT_HALLOWEEN_EVENT = true;
               this.EVENT_HALLOWEEN_PAY_PET = true;
               this.EVENT_MOL_CODE = true;
               this.EVENT_NEW_YEAR = true;
               this.EVENT_PAYMENT_SKILL = true;
               break;
            case AppData.YM:
               this.EVENT_MINIK_PROMOTION = true;
               break;
            case AppData.RR:
               this.EVENT_RR_EXAM_PROMOTE = true;
               this.EVENT_RR_DRAGON_BOAT = true;
               break;
            default:
               this.EVENT_HALLOWEEN_PREMIUM = true;
               this.EVENT_HALLOWEEN_PACKAGE = true;
               this.EVENT_HALLOWEEN_EVENT = true;
               this.EVENT_HALLOWEEN_PAY_PET = true;
         }
      }
      
      private function checkExam() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               this.EXAM_CHUNIN = true;
               this.EXAM_JOUNIN = true;
               this.EXAM_S_JOUNIN = true;
               this.EXAM_CHUNIN_PANEL = true;
               this.EXAM_JOUNIN_PANEL = true;
               this.EXAM_S_JOUNIN_PANEL = true;
               this.EXAM_TUTOR_PANEL = true;
               break;
            case AppData.YM:
               this.EXAM_CHUNIN = true;
               this.EXAM_JOUNIN = true;
               this.EXAM_CHUNIN_PANEL = true;
               this.EXAM_JOUNIN_PANEL = true;
               break;
            case AppData.RR:
               this.EXAM_CHUNIN = true;
               this.EXAM_CHUNIN_PANEL = true;
               this.EXAM_JOUNIN = true;
               this.EXAM_JOUNIN_PANEL = true;
               break;
            default:
               this.EXAM_CHUNIN = true;
               this.EXAM_JOUNIN = true;
               this.EXAM_S_JOUNIN = true;
               this.EXAM_CHUNIN_PANEL = true;
               this.EXAM_JOUNIN_PANEL = true;
         }
      }
      
      private function checkFeature() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
               this.FEATURE_GIFT = true;
            case AppData.OK:
            case AppData.MP:
               this.FEATURE_DAILY_TASK = true;
               this.FEATURE_INVITE_REWARD = true;
               this.FEATURE_ACHIEVEMENT = true;
               this.FEATURE_MAIL = true;
               this.FEATURE_EMBLEM_DAILY_GIFT = true;
               this.FEATURE_DAILY_SCRATCH = true;
               this.FEATURE_PVP = true;
               this.FEATURE_CLAN = true;
               this.FEATURE_DAILY_LUCK_DRAW = true;
               this.FEATURE_ESSENCE = true;
               this.FEATURE_ESSENCE_ITEM500 = true;
               this.FEATURE_MATERIAL = true;
               this.FEATURE_REQUEST = true;
               this.FEATURE_TALENT = true;
               this.MISSION_GRADE_A = true;
               this.FEATURE_BLACKSMITH = true;
               this.FEATURE_RESET_SKILL = true;
               this.FEATURE_RESET_TALENT = true;
               this.FEATURE_RENAME_CHAR = true;
               this.FEATURE_BLOODLINE = true;
               this.FEATURE_PAYMENT_PACKAGE = true;
               this.FEATURE_PET_LEARN_SKILL_BY_TOKEN = true;
               this.FEATURE_UPGRADE_SKILL = true;
               this.FEATURE_EXPIRY_ITEM = true;
               break;
            case AppData.YM:
               this.FEATURE_ROULETTE = true;
               this.FEATURE_DAILY_TASK = true;
               this.FEATURE_ACHIEVEMENT = true;
               this.FEATURE_MAIL = true;
               this.FEATURE_TALENT = true;
               this.MISSION_GRADE_A = true;
               this.FEATURE_BLACKSMITH = true;
               this.FEATURE_RESET_SKILL = true;
               this.FEATURE_RENAME_CHAR = true;
               this.FEATURE_BLOODLINE = true;
               break;
            case AppData.RR:
               this.FEATURE_DAILY_TASK = true;
               this.FEATURE_GIFT = true;
               this.FEATURE_INVITE_REWARD = true;
               this.FEATURE_ACHIEVEMENT = true;
               this.FEATURE_MAIL = true;
               this.FEATURE_ROULETTE = true;
               this.FEATURE_DAILY_SCRATCH = true;
               this.FEATURE_REQUEST = true;
               this.FEATURE_NEW_CHAR_DAILY_REWARDS = true;
               this.FEATURE_FD_KUNAI_CURRENCY = true;
               this.FEATURE_ESSENCE = true;
               this.FEATURE_MATERIAL = true;
               this.FEATURE_PET_LEARN_SKILL_BY_TOKEN = true;
               this.FEATURE_HUNTING_BOSS_EXTRA_MATERIAL = true;
               this.FEATURE_SKILL_HALF_GOLD = true;
               this.FEATURE_DOUBLE_XP = true;
               this.FEATURE_PVP = true;
               this.MISSION_GRADE_A = true;
               this.FEATURE_ESSENCE_ITEM500 = true;
               this.FEATURE_RESET_SKILL = true;
               this.FEATURE_BLOODLINE = true;
               this.FEATURE_TALENT = true;
               this.FEATURE_SHOPPACKAGE = true;
               this.FEATURE_EMBLEM_DAILY_GIFT = true;
               this.FEATURE_DAILY_TASK_2 = true;
               break;
            default:
               this.FEATURE_TALENT = true;
               this.FEATURE_PVP = true;
               this.MISSION_GRADE_A = true;
         }
      }
      
      private function checkOthers() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
               this.PANEL_RECRUIT_FRIEND_2 = true;
               this.PANEL_VISIT_FRIEND_2 = true;
               this.PANEL_MISSION_2 = true;
               this.PANEL_CHALLENGE_FD_1 = true;
               this.PANEL_HUNTING_HOUSE_2 = true;
               break;
            case AppData.YM:
               this.PANEL_RECRUIT_FRIEND_2 = true;
               this.PANEL_VISIT_FRIEND_2 = true;
               this.PANEL_MISSION_2 = true;
               this.PANEL_CHALLENGE_FD_1 = true;
               break;
            case AppData.RR:
               this.PANEL_RECRUIT_FRIEND_2 = true;
               this.PANEL_VISIT_FRIEND_2 = true;
               this.PANEL_MISSION_2 = true;
               this.PANEL_CHALLENGE_FD_2 = true;
               this.PANEL_HUNTING_HOUSE_2 = true;
               this.PANEL_GIFT_BAG_2 = true;
               this.PANEL_DAILY_WALLFEED = true;
               this.PANEL_TUTORIAL_2 = true;
               this.FEATURE_LEVEL_CONTROL = true;
               break;
            default:
               this.PANEL_RECRUIT_FRIEND_2 = true;
               this.PANEL_VISIT_FRIEND_2 = true;
               this.PANEL_MISSION_2 = true;
               this.PANEL_CHALLENGE_FD_1 = true;
         }
      }
      
      public function runExtraBlock() : void
      {
         switch(this.usedAppType)
         {
            case AppData.FB:
            case AppData.MP:
            case AppData.OK:
               break;
            case AppData.YM:
               this.disableList.bodySets = [1138,1139];
               this.disableList.skills = [368,369];
               this.disableList.items = [29,30,31,32];
               this.disableList.backItems = [128,130,131,132,146,147];
               break;
            case AppData.RR:
               this.disableList.bodySets = [1138,1139];
               this.disableList.skills = [];
               this.disableList.items = [29,30,31,32];
               break;
            default:
               this.disableList.bodySets = [1138,1139];
               this.disableList.skills = [368,369];
         }
         this.runExtraBlock_Mission();
         this.runExtraBlock_Skill();
         this.runExtraBlock_Weapon();
         this.runExtraBlock_BackItem();
         this.runExtraBlock_Item();
         this.runExtraBlock_BodySet();
      }
      
      public function runExtraBlock_Mission() : void
      {
         var _loc1_:uint = 0;
         var _loc2_:Array = Central.main.MISSION_DATA_AA.arr;
         _loc1_ = 0;
         while(_loc1_ < this.disableList.missions.length)
         {
            Central.main.MISSION_DATA_AA.removeById("msn" + this.disableList.missions[_loc1_]);
            _loc1_++;
         }
         if(!this.EXAM_CHUNIN)
         {
            _loc1_ = 0;
            while(_loc1_ < Data.EXAM_CHUNIN_ARR.length)
            {
               Central.main.MISSION_DATA_AA.removeById(Data.EXAM_CHUNIN_ARR[_loc1_]);
               _loc1_++;
            }
         }
         if(!this.EXAM_JOUNIN)
         {
            _loc1_ = 0;
            while(_loc1_ < Data.EXAM_JOUNIN_ARR.length)
            {
               Central.main.MISSION_DATA_AA.removeById(Data.EXAM_JOUNIN_ARR[_loc1_]);
               _loc1_++;
            }
         }
         if(!this.EXAM_S_JOUNIN)
         {
            _loc1_ = 0;
            while(_loc1_ < Data.EXAM_SPECIAL_JOUNIN_ARR.length)
            {
               Central.main.MISSION_DATA_AA.removeById(Data.EXAM_SPECIAL_JOUNIN_ARR[_loc1_]);
               _loc1_++;
            }
         }
      }
      
      public function runExtraBlock_Weapon() : *
      {
         var _loc1_:Array = Central.main.WEAPON_DATA.toArray();
         var _loc2_:int = 0;
         while(_loc2_ < this.disableList.weapons.length)
         {
            Central.main.WEAPON_DATA.remove("wpn" + this.disableList.weapons[_loc2_]);
            _loc2_++;
         }
      }
      
      public function runExtraBlock_Skill() : *
      {
         var _loc1_:* = 0;
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         var _loc3_:int = 0;
         while(_loc3_ < this.disableList.skills.length)
         {
            _loc1_ = 0;
            while(_loc1_ < _loc2_.length)
            {
               if(_loc2_[_loc1_].id == "skill" + this.disableList.skills[_loc3_])
               {
                  _loc2_.splice(_loc1_,1);
                  _loc1_--;
               }
               _loc1_++;
            }
            _loc3_++;
         }
         Central.main.SKILL_DATA_ARR = _loc2_;
      }
      
      public function runExtraBlock_BackItem() : *
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.disableList.backItems.length)
         {
            Central.main.BACK_ITEM_DATA.remove("back" + this.disableList.backItems[_loc1_]);
            _loc1_++;
         }
      }
      
      private function runExtraBlock_Item() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < this.disableList.items.length)
         {
            Central.main.ITEM_DATA.remove("item" + this.disableList.items[_loc1_]);
            _loc1_++;
         }
      }
      
      private function runExtraBlock_BodySet() : void
      {
         var _loc1_:String = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.disableList.bodySets.length)
         {
            if(Central.main.BODY_SET_BOY["set" + this.disableList.bodySets[_loc2_]])
            {
               delete Central.main.BODY_SET_BOY["set" + this.disableList.bodySets[_loc2_]];
            }
            else if(Central.main.BODY_SET_GIRL["set" + this.disableList.bodySets[_loc2_]])
            {
               delete Central.main.BODY_SET_GIRL["set" + this.disableList.bodySets[_loc2_]];
            }
            _loc2_++;
         }
         for(_loc1_ in Central.main.BODY_SET_BOY)
         {
            if(Central.main.BODY_SET_BOY[_loc1_].id == [])
            {
               delete Central.main.BODY_SET_BOY[_loc1_];
            }
         }
      }
      
      private function runLvRangeBlock() : void
      {
         var _loc1_:int = 0;
         if(!this.LV_RANGE_01_20)
         {
            _loc1_ = 0;
         }
         else if(!this.LV_RANGE_21_40)
         {
            _loc1_ = 20;
         }
         else if(!this.LV_RANGE_41_60)
         {
            _loc1_ = 40;
         }
         else if(!this.LV_RANGE_61_80)
         {
            _loc1_ = 60;
         }
         if(_loc1_ != 0)
         {
            this.runLvRangeBlock_Mission(_loc1_);
            this.runLvRangeBlock_Skill(_loc1_);
            this.runLvRangeBlock_Weapon(_loc1_);
            this.runLvRangeBlock_BackItem(_loc1_);
            this.runLvRangeBlock_Item(_loc1_);
            this.runLvRangeBlock_BodySet(_loc1_);
         }
      }
      
      private function runLvRangeBlock_Mission(param1:int) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Array = Central.main.MISSION_DATA_AA.arr;
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc2_ = _loc3_[_loc4_];
            if(_loc2_.level >= param1)
            {
               Central.main.MISSION_DATA_AA.removeById(_loc2_.id);
               _loc4_--;
            }
            _loc4_++;
         }
      }
      
      private function runLvRangeBlock_Skill(param1:int) : void
      {
         var _loc2_:Array = Central.main.SKILL_DATA_ARR;
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].level > param1)
            {
               _loc2_.splice(_loc3_,1);
               _loc3_--;
            }
            _loc3_++;
         }
         Central.main.SKILL_DATA_ARR = _loc2_;
      }
      
      private function runLvRangeBlock_Weapon(param1:int) : void
      {
         var _loc2_:Array = Central.main.WEAPON_DATA.toArray();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].level > param1)
            {
               Central.main.WEAPON_DATA.remove(_loc2_[_loc3_].id);
            }
            _loc3_++;
         }
      }
      
      private function runLvRangeBlock_BackItem(param1:int) : void
      {
         var _loc2_:Array = Central.main.BACK_ITEM_DATA.toArray();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].level > param1)
            {
               Central.main.BACK_ITEM_DATA.remove(_loc2_[_loc3_].id);
            }
            _loc3_++;
         }
      }
      
      private function runLvRangeBlock_Item(param1:int) : void
      {
         var _loc2_:Array = Central.main.ITEM_DATA.toArray();
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            if(_loc2_[_loc3_].level > param1)
            {
               Central.main.ITEM_DATA.remove(_loc2_[_loc3_].id);
            }
            _loc3_++;
         }
      }
      
      private function runLvRangeBlock_BodySet(param1:int) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in Central.main.BODY_SET_BOY)
         {
            if(Central.main.BODY_SET_BOY[_loc2_].level > param1)
            {
               delete Central.main.BODY_SET_BOY[_loc2_];
            }
         }
         for(_loc2_ in Central.main.BODY_SET_GIRL)
         {
            if(Central.main.BODY_SET_GIRL[_loc2_].level > param1)
            {
               delete Central.main.BODY_SET_GIRL[_loc2_];
            }
         }
      }
      
      private function isLocal() : Boolean
      {
         switch(AppData.type)
         {
            case AppData.FB:
            case AppData.OK:
            case AppData.MP:
            case AppData.YM:
            case AppData.RR:
               return false;
            default:
               return true;
         }
      }
   }
}

