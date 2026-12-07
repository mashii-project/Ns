package ninjasaga
{
   import com.utils.Out;
   import flash.display.*;
   import flash.events.*;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.PetData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   public class Toolkit
   {
      
      public function Toolkit()
      {
         super();
      }
      
      public static function setRedirect(param1:String, param2:*) : void
      {
         Central.main.RedirectData = {
            "type":param1,
            "item":param2
         };
      }
      
      public static function clearRedirect() : void
      {
         Central.main.RedirectData = null;
      }
      
      public static function getDisplayData(param1:String, param2:Object = null) : Object
      {
         var _loc3_:MovieClip = null;
         var _loc5_:MovieClip = null;
         var _loc6_:Object = null;
         var _loc7_:String = null;
         var _loc8_:int = 0;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:* = undefined;
         var _loc13_:MovieClip = null;
         var _loc4_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc9_:int = 1;
         if(param1.indexOf("huntermaster") >= 0)
         {
            _loc10_ = "dummy";
            _loc6_ = {
               "id":"huntermaster",
               "crystal":0
            };
            _loc4_ = Central.main.getLib(param1);
            _loc7_ = Central.main.langLib.get(1662)[30];
         }
         if(param1.indexOf("boss") >= 0)
         {
            _loc10_ = "dummy";
            _loc6_ = {
               "id":param1,
               "crystal":0
            };
            _loc4_ = Central.main.getLib(param1);
            switch(param1)
            {
               case "bossa":
                  _loc7_ = Central.main.langLib.get(1662)[37];
                  break;
               case "bossb":
                  _loc7_ = Central.main.langLib.get(1662)[38];
                  break;
               case "bossc":
                  _loc7_ = Central.main.langLib.get(1662)[39];
                  break;
               case "bossd":
                  _loc7_ = Central.main.langLib.get(1662)[40];
            }
         }
         if(param1.indexOf("wpn") >= 0)
         {
            _loc10_ = "wpn";
            _loc6_ = Central.main.WEAPON_DATA.find(param1);
            Item.getWeaponIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,param1);
         }
         if(param1.indexOf("set") >= 0)
         {
            _loc10_ = "set";
            _loc6_ = Central.main.BODY_SET_BOY[param1];
            if(_loc6_ == null)
            {
               _loc6_ = Central.main.BODY_SET_GIRL[param1];
            }
            Item.getClothIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,param1);
         }
         if(param1.indexOf("back") >= 0)
         {
            _loc10_ = "back";
            _loc6_ = Central.main.BACK_ITEM_DATA.find(param1);
            Item.getBackItemIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,param1);
         }
         if(param1.indexOf("hair") >= 0)
         {
            _loc10_ = "hair";
            _loc6_ = Central.main.HAIR_DATA.find(param1);
            Item.getHairIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_HAIR,param1);
         }
         if(param1.indexOf("item") >= 0)
         {
            _loc6_ = Central.main.ITEM_DATA.find(param1);
            if(_loc6_)
            {
               _loc10_ = "item";
               Item.getItemIcon(_loc6_.id,_loc4_);
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,param1);
            }
            if(!_loc6_)
            {
               _loc6_ = Central.main.ESSENCE_DATA.find(param1);
               if(_loc6_)
               {
                  _loc10_ = "essence";
                  Item.getEssenceIcon(_loc6_.id,_loc4_);
                  _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,param1);
               }
            }
            if(!_loc6_)
            {
               _loc6_ = Central.main.MATERIAL_DATA.find(param1);
               if(_loc6_)
               {
                  _loc10_ = "material";
                  Item.getMaterialIcon(_loc6_.id,_loc4_);
                  _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,param1);
               }
            }
            trace("type :>>" + _loc10_);
         }
         if(param1.indexOf("skill") >= 0)
         {
            _loc10_ = "skill";
            _loc6_ = Central.main.SKILL_DATA[param1];
            _loc4_ = Central.main.getLib(_loc6_.swfName);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc6_.id);
         }
         if(param1.indexOf("pet") >= 0)
         {
            _loc10_ = "pet";
            _loc8_ = Number(param1.replace(/pet/,""));
            _loc11_ = PetData.petDataArr;
            for each(_loc12_ in _loc11_)
            {
               if(Number(_loc12_.id) == _loc8_)
               {
                  _loc6_ = _loc12_;
                  break;
               }
            }
            _loc5_ = new MovieClip();
            _loc13_ = Central.main.getLib("LoadingMc");
            _loc13_.x = 90;
            _loc13_.y = 100;
            _loc5_.addChild(_loc13_);
            Item.getPetModel(_loc6_.id,_loc5_);
            Item.getPetIcon(_loc6_,_loc4_);
            _loc7_ = "<b>" + _loc6_.name + "</b><br>" + Central.main.langLib.titleTxt(TitleData.PETS) + "<br><br>" + _loc6_.description;
         }
         if(param1.indexOf("fk") >= 0)
         {
            _loc10_ = "fk";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("Item_fk");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.KUNAI) + " x " + _loc8_;
         }
         if(param1.indexOf("gold") >= 0)
         {
            _loc10_ = "gold";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("Item_gold");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.GOLD) + " x " + _loc8_;
         }
         if(param1.indexOf("token") >= 0)
         {
            _loc10_ = "token";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("Item_token");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.TOKEN) + " x " + _loc8_;
         }
         if(param1.indexOf("xp") >= 0)
         {
            _loc10_ = "xp";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("Item_xp");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.XP) + " x " + _loc8_;
         }
         if(param1.indexOf("MGT_") >= 0)
         {
            _loc10_ = "mgt";
            _loc7_ = param1.slice(param1.length - 1,param1.length) + Central.main.langLib.titleTxt(TitleData.REWARD_MAGATAMA);
            _loc8_ = Number(param1.replace("MGT_",""));
            _loc6_ = {"id":_loc8_};
            _loc4_ = Central.main.getLib(param1);
         }
         if(_loc10_ == null)
         {
            Out.error("Item :: getDisplayData :: ",param1 + " not found :: ");
         }
         if(_loc6_.crystal == null)
         {
            _loc6_.crystal = _loc6_.token;
         }
         if(_loc10_ == "mgt" || _loc10_ == "fk" || _loc10_ == "gold" || _loc10_ == "xp" || _loc10_ == "token")
         {
            _loc4_.x = -50;
            _loc4_.y = -100;
            _loc4_.height = _loc4_.width = 120;
         }
         return {
            "mc":_loc4_,
            "mcFullBody":_loc5_,
            "itemData":_loc6_,
            "type":_loc10_,
            "tooltip":_loc7_,
            "amount":_loc9_,
            "petdata":param2
         };
      }
      
      public static function DisplayDataAddInventory(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         if(param1.type != "xp" && param1.type != "gold" && param1.type != "fk")
         {
            _loc2_ = 0;
            while(_loc2_ < param1.amount)
            {
               switch(param1.type)
               {
                  case "wpn":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String(param1.itemData.id));
                     break;
                  case "set":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(param1.itemData.id));
                     break;
                  case "back":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,String(param1.itemData.id));
                     break;
                  case "item":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ITEM,String(param1.itemData.id));
                     break;
                  case "material":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_MATERIAL,String(param1.itemData.id));
                     break;
                  case "essence":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(param1.itemData.id));
                     break;
                  case "skill":
                     Central.main.getMainChar().addNewSkill(param1.itemData.id,blank);
                     break;
                  case "hair":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,param1.itemData.id);
                     break;
                  case "pet":
                     _loc3_ = Central.main.dataParser.parsePetData(param1.petdata,true);
                     Central.main.getMainChar().initStandbyPet(_loc3_,param1.petdata.swfName,param1.petdata.clsName);
                     Central.main.loadSwf(["swf/pets/" + param1.petdata.swfName + ".swf"],loadPetFinish,{"petdata":param1.petdata},Central.main.langLib.get(102));
                     break;
                  case "hair":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,param1.itemData.id);
                     break;
                  case "mgt":
                     Out.debug("toolkit","mgt: id: " + param1.itemData.id);
                     Central.main.getMainChar().addMagatama(param1.itemData.id);
               }
               _loc2_++;
            }
         }
         else
         {
            switch(param1.type)
            {
               case "xp":
                  Out.debug("toolkit","xp: amount: " + param1.amount);
                  Central.main.getMainChar().showLevelUp(Central.main.getMainChar().updateXP(param1.amount));
                  break;
               case "gold":
                  Central.main.getMainChar().updateGold(param1.amount);
                  break;
               case "fk":
                  Central.main.getMainChar().updateKunai(param1.amount);
            }
         }
      }
      
      private static function blank() : *
      {
      }
      
      private static function loadPetFinish(param1:Object = null, param2:Object = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(param1)
         {
            _loc3_ = Central.main.getMainChar().pets;
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               if(_loc3_[_loc4_].getPetId() == param2.petdata.id)
               {
                  _loc3_[_loc4_].loadedSwf = param1["swf/pets/" + param2.petdata.swfName + ".swf"];
               }
               _loc4_++;
            }
            Central.main.updateMenu();
         }
      }
   }
}

