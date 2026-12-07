package ninjasaga.data
{
   public final class PetData
   {
      
      private static var _petData:Object;
      
      private static var _petDataArr:Array;
      
      public static const TYPE_OFFENSIVE:uint = 1;
      
      public static const TYPE_DEFENSIVE:uint = 2;
      
      public static const TYPE_SUPPORTIVE:uint = 3;
      
      public static const petSkillGold:Array = [10000,10000,20000,30000,40000,50000];
      
      public static const petSkillToken:Array = [0,50,80,100,150,200];
      
      public static const petSkillMgt_type5:Array = [{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:5,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:6,
         2:4,
         3:2,
         4:0,
         5:0
      },{
         1:10,
         2:8,
         3:6,
         4:4,
         5:2
      }];
      
      public static const petSkillMgt_type6:Array = [{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:5,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:6,
         2:4,
         3:2,
         4:0,
         5:0
      },{
         1:10,
         2:8,
         3:6,
         4:4,
         5:2
      }];
      
      public static const petSkillMaterial_type5:Array = [{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":2,
         "item635":2
      },{
         "item634":5,
         "item635":5
      },{
         "item634":10,
         "item635":10
      }];
      
      public static const petSkillMaterial_type6:Array = [{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":2,
         "item635":2
      },{
         "item634":5,
         "item635":5
      },{
         "item634":10,
         "item635":10
      }];
      
      public static const petSkillGold_special:Array = [0,20,50,100,500,1000];
      
      public static const petSkillGold_type3:Array = [0,2000,4000];
      
      public static const petSkillMgt_special:Array = [{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:1,
         2:0,
         3:0,
         4:0,
         5:0
      }];
      
      public static const petSkillMgt_type3:Array = [{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      },{
         1:0,
         2:0,
         3:0,
         4:0,
         5:0
      }];
      
      public static const petSkillMaterial_special:Array = [{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":1,
         "item635":1
      }];
      
      public static const petSkillMaterial_type3:Array = [{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      },{
         "item634":0,
         "item635":0
      }];
      
      public function PetData()
      {
         super();
      }
      
      private static function initPetData() : void
      {
         _petData = {};
         _petData[1] = {
            "id":1,
            "swfName":"toad_1",
            "clsName":"Toad_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":2,
            "vendor":true,
            "gold":0,
            "token":400,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[2] = {
            "id":2,
            "swfName":"bird_1",
            "clsName":"Bird_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":2,
            "defend_rate":2,
            "support_rate":2,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[3] = {
            "id":3,
            "swfName":"cat_1",
            "clsName":"Cat_1",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[4] = {
            "id":4,
            "swfName":"dog_1",
            "clsName":"Dog_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":2,
            "defend_rate":0,
            "support_rate":2,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[5] = {
            "id":5,
            "swfName":"pig_1",
            "clsName":"Pig_1",
            "name":"",
            "type":TYPE_DEFENSIVE,
            "attack_rate":1,
            "defend_rate":3,
            "support_rate":3,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[6] = {
            "id":6,
            "swfName":"snake_1",
            "clsName":"Snake_1",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[7] = {
            "id":7,
            "swfName":"reindeer_1",
            "clsName":"Reindeer_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":400,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[8] = {
            "id":8,
            "swfName":"turtle_1",
            "clsName":"Turtle_1",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":1,
            "defend_rate":2,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[9] = {
            "id":9,
            "swfName":"bunny_easter_free",
            "clsName":"BunnyEasterFree",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":1,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[10] = {
            "id":10,
            "swfName":"bunny_1",
            "clsName":"Bunny_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":true,
            "gold":0,
            "token":400,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[11] = {
            "id":11,
            "swfName":"snake_2",
            "clsName":"Snake_2",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":true,
            "gold":0,
            "token":400,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[12] = {
            "id":12,
            "swfName":"dog_2",
            "clsName":"Dog_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":0,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[13] = {
            "id":13,
            "swfName":"pig_2",
            "clsName":"Pig_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":true,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[14] = {
            "id":14,
            "swfName":"dummy_pet",
            "clsName":"Dummy_pet",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":0,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[15] = {
            "id":15,
            "swfName":"pumpkin_1",
            "clsName":"Pumpkin_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":0,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[16] = {
            "id":16,
            "swfName":"bat_1",
            "clsName":"Bat_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":true,
            "gold":0,
            "token":400,
            "premium":true,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[17] = {
            "id":17,
            "swfName":"bat_2",
            "clsName":"Bat_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":10000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[18] = {
            "id":18,
            "swfName":"turkey_1",
            "clsName":"Turkey_1",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[19] = {
            "id":19,
            "swfName":"snowman_1",
            "clsName":"Snowman_1",
            "name":"",
            "type":TYPE_DEFENSIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":100000,
            "token":0,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[20] = {
            "id":20,
            "swfName":"festival_1",
            "clsName":"Festival_1",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":1,
            "defend_rate":2,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":10000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[23] = {
            "id":23,
            "swfName":"bird_4",
            "clsName":"Bird_4",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":1,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":9999,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[33] = {
            "id":33,
            "swfName":"raccoon_1",
            "clsName":"Raccoon_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":2,
            "defend_rate":2,
            "support_rate":2,
            "vendor":false,
            "gold":0,
            "token":10000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[56] = {
            "id":56,
            "swfName":"pig_3",
            "clsName":"Pig_3",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":10000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_special
         };
         _petData[63] = {
            "id":63,
            "swfName":"bunny_5",
            "clsName":"Bunny_5",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":0,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":10000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[64] = {
            "id":64,
            "swfName":"bunny_6",
            "clsName":"Bunny_6",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":0,
            "support_rate":2,
            "vendor":false,
            "gold":0,
            "token":10000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[66] = {
            "id":66,
            "swfName":"bird_8",
            "clsName":"Bird_8",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type5
         };
         _petData[67] = {
            "id":67,
            "swfName":"pumpkin_2",
            "clsName":"Pumpkin_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[69] = {
            "id":69,
            "swfName":"reindeer_2",
            "clsName":"Reindeer_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[70] = {
            "id":70,
            "swfName":"dragon_1",
            "clsName":"Dragon_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[72] = {
            "id":72,
            "swfName":"valentinebear",
            "clsName":"Valentinebear",
            "name":"",
            "type":TYPE_DEFENSIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type3
         };
         _petData[57] = {
            "id":57,
            "swfName":"bunny_2",
            "clsName":"Bunny_2",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[59] = {
            "id":59,
            "swfName":"bunny_4",
            "clsName":"Bunny_4",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":1000000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[65] = {
            "id":65,
            "swfName":"fox_1",
            "clsName":"Fox_1",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":2,
            "vendor":false,
            "gold":0,
            "token":5500,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[68] = {
            "id":68,
            "swfName":"snake_0",
            "clsName":"Snake_0",
            "name":"",
            "type":TYPE_OFFENSIVE,
            "attack_rate":3,
            "defend_rate":1,
            "support_rate":1,
            "vendor":false,
            "gold":0,
            "token":5500,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[71] = {
            "id":71,
            "swfName":"tail_7",
            "clsName":"Tail_7",
            "name":"",
            "type":TYPE_DEFENSIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":5500,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[73] = {
            "id":73,
            "swfName":"tail_6",
            "clsName":"Tail_6",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":2,
            "vendor":false,
            "gold":0,
            "token":5000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[74] = {
            "id":74,
            "swfName":"tail_5",
            "clsName":"Tail_5",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":2,
            "defend_rate":1,
            "support_rate":2,
            "vendor":false,
            "gold":0,
            "token":5000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         _petData[86] = {
            "id":86,
            "swfName":"tail_4_3",
            "clsName":"Tail_4_3",
            "name":"",
            "type":TYPE_SUPPORTIVE,
            "attack_rate":1,
            "defend_rate":1,
            "support_rate":3,
            "vendor":false,
            "gold":0,
            "token":1000,
            "premium":false,
            "description":"",
            "magatama":petSkillMgt_type6
         };
         var _loc1_:PetDataLang = new PetDataLang();
         _loc1_.PetDataLang_Process(_petData);
      }
      
      public static function get petForceUpdate() : Object
      {
         initPetData();
         return _petData;
      }
      
      public static function get petData() : Object
      {
         if(_petData == null)
         {
            initPetData();
         }
         return _petData;
      }
      
      public static function get petDataArr() : Array
      {
         var _loc2_:Object = null;
         var _loc1_:Object = petData;
         if(_petDataArr == null)
         {
            _petDataArr = [];
            for each(_loc2_ in _loc1_)
            {
               _petDataArr.push(_loc2_);
            }
         }
         return _petDataArr;
      }
      
      public static function getpetName(param1:int) : String
      {
         var _loc2_:int = 0;
         while(_loc2_ < petDataArr.length)
         {
            if(param1 == petDataArr[_loc2_].id)
            {
               return petDataArr[_loc2_].name;
            }
            _loc2_++;
         }
         return "";
      }
   }
}

