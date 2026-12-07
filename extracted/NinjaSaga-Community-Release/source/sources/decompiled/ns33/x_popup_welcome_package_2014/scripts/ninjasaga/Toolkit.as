package ninjasaga
{
   import com.utils.Out;
   import flash.display.*;
   import flash.events.*;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   import ninjasaga.dbclass.DBCharacter;
   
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
         var _loc12_:String = null;
         var _loc13_:Object = null;
         var _loc14_:MovieClip = null;
         var _loc4_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc9_:int = 1;
         if(param1.indexOf("scratch") >= 0)
         {
            _loc10_ = "dummy";
            _loc6_ = {
               "id":"scratch",
               "crystal":0
            };
            _loc4_ = Central.main.getLib("scratch_card");
            _loc4_["txt"].text = "";
            _loc7_ = Central.main.langLib.get(1681)[51];
         }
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
         if(param1.indexOf("emblem") >= 0)
         {
            _loc10_ = "dummy";
            _loc6_ = {
               "id":"emblem",
               "crystal":0
            };
            _loc4_ = Central.main.getLib("emblemIcon");
            _loc7_ = Central.main.langLib.get(1665)[22];
         }
         if(param1.indexOf("wpn") >= 0)
         {
            _loc10_ = "wpn";
            _loc6_ = Central.main.WEAPON_DATA.find(param1);
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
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
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
            Item.getClothIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,param1);
         }
         if(param1.indexOf("back") >= 0)
         {
            _loc10_ = "back";
            _loc6_ = Central.main.BACK_ITEM_DATA.find(param1);
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
            Item.getBackItemIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,param1);
         }
         if(param1.indexOf("hair") >= 0)
         {
            _loc10_ = "hair";
            _loc6_ = Central.main.HAIR_DATA.find(param1);
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
            Item.getHairIcon(_loc6_.id,_loc4_);
            _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_HAIR,param1);
         }
         if(param1.indexOf("item") >= 0 || param1.indexOf("material") >= 0)
         {
            _loc6_ = Central.main.ITEM_DATA.find(param1);
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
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
               _loc11_ = [];
               _loc11_ = param1.split("_");
               param1 = _loc11_[0];
               _loc6_ = Central.main.CURRENCY_DATA.find(param1);
               if(_loc6_)
               {
                  _loc10_ = "currency";
                  if(String(param1).indexOf("item741") >= 0 || String(param1).indexOf("item742") >= 0)
                  {
                     _loc4_ = Central.main.getLib("item_741");
                     if(_loc11_[1] != null)
                     {
                        _loc8_ = int(_loc11_[1]);
                        _loc4_.txt.text = _loc8_;
                     }
                     _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
                  else
                  {
                     Item.getCurrencyIcon(_loc6_.id,_loc4_);
                     _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
               }
            }
            if(!_loc6_)
            {
               if(param1.indexOf("material") >= 0)
               {
                  _loc12_ = String(param1).replace("material","item");
               }
               else
               {
                  _loc12_ = param1;
               }
               _loc6_ = Central.main.MATERIAL_DATA.find(_loc12_);
               if(_loc6_)
               {
                  _loc10_ = "material";
                  Item.getMaterialIcon(_loc6_.id,_loc4_);
                  _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,_loc12_);
               }
            }
         }
         if(param1.indexOf("skill") >= 0)
         {
            if(int(param1.replace("skill","")) >= 3500)
            {
               _loc10_ = "senjutsu";
               _loc6_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_" + param1];
               if(Central.main.dataFilter(_loc6_) == false)
               {
                  return null;
               }
               _loc4_ = Central.main.getLib(_loc6_.swf_name);
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SENJUTSU,"senjutsu_" + _loc6_.skill_id);
            }
            else
            {
               _loc10_ = "skill";
               _loc6_ = Central.main.SKILL_DATA[param1];
               if(Central.main.dataFilter(_loc6_) == false)
               {
                  return null;
               }
               _loc4_ = Central.main.getLib(_loc6_.swfName);
               _loc7_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc6_.id);
            }
         }
         if(param1.indexOf("pet") >= 0)
         {
            _loc10_ = "pet";
            _loc13_ = Central.main.PET_DATA.find(param1);
            if(_loc13_)
            {
               _loc6_ = _loc13_;
            }
            if(Central.main.dataFilter(_loc6_) == false)
            {
               return null;
            }
            _loc5_ = new MovieClip();
            _loc14_ = Central.main.getLib("LoadingMc");
            _loc14_.x = 90;
            _loc14_.y = 100;
            _loc5_.addChild(_loc14_);
            Item.getPetModel(_loc6_.id,_loc5_);
            Item.getPetIcon(_loc6_,_loc4_);
            _loc7_ = "<b>" + _loc6_.name + "</b><br>(" + Central.main.langLib.titleTxt(TitleData.PETS) + ")<br><br>" + _loc6_.description;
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
         if(param1.indexOf("friendshipkunai") >= 0)
         {
            _loc10_ = "friendshipkunai";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("FriendshipKunaiIcon");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.KUNAI) + " x " + _loc8_;
         }
         if(param1.indexOf("gold") >= 0)
         {
            _loc10_ = "gold";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("GoldIcon");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.GOLD) + " x " + _loc8_;
         }
         if(param1.indexOf("token") >= 0)
         {
            _loc10_ = "token";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("TokenIcon");
            _loc4_.txt.text = _loc8_;
            _loc7_ = Central.main.langLib.titleTxt(TitleData.TOKEN) + " x " + _loc8_;
         }
         if(param1.indexOf("tp") >= 0)
         {
            _loc10_ = "tp";
            _loc8_ = Number(param1.replace(_loc10_,""));
            _loc6_ = {"id":_loc10_};
            _loc9_ = _loc8_;
            _loc4_ = Central.main.getLib("TPIcon");
            _loc4_.txt.text = _loc8_;
            _loc7_ = "TP" + " x " + _loc8_;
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
         if(_loc10_ == null)
         {
            Out.error("Toolkit :: getDisplayData :: ","type not found :: " + param1);
         }
         if(_loc6_.crystal == null)
         {
            _loc6_.crystal = _loc6_.token;
         }
         if(_loc10_ == "fk" || _loc10_ == "xp")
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
      
      public static function checkInventory(param1:String) : Boolean
      {
         switch(param1)
         {
            case "wpn":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + 1 < Data.INV_SPACE_WEAPON)
               {
                  return true;
               }
               break;
            case "set":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + 1 < Data.INV_SPACE_BODYSET)
               {
                  return true;
               }
               break;
            case "back":
               if(Central.main.getMainChar().getBackItem() != "")
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + 1 < Data.INV_SPACE_BACKITEM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length < Data.INV_SPACE_BACKITEM)
               {
                  return true;
               }
               break;
            case "item":
               if(Account.getAccountType() == Account.FREE)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length < Data.INV_SPACE_FREE)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length < Data.INV_SPACE_PREMIUM)
               {
                  return true;
               }
               break;
            case "material":
               if(Account.getAccountType() == Account.PREMIUM)
               {
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length < Data.INV_SPACE_MATERIAL_PREMIUM)
                  {
                     return true;
                  }
               }
               else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length < Data.INV_SPACE_MATERIAL_FREE)
               {
                  return true;
               }
               break;
            case "essence":
               if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length < Data.INV_SPACE_ESSENCE)
               {
                  return true;
               }
               break;
            case "pet":
               if(Central.main.getMainChar().pets.length + 1 < Data.INV_PETS_MAXNUM)
               {
                  return true;
               }
               break;
            default:
               return true;
         }
         return false;
      }
      
      public static function DisplayDataAddInventory(param1:Object, param2:Boolean = false, param3:Function = null, param4:Object = null) : void
      {
         var _loc6_:DBCharacter = null;
         var _loc5_:int = 0;
         if(param1.type != "xp" && param1.type != "gold" && param1.type != "fk" && param1.type != "token" && param1.type != "tp")
         {
            _loc5_ = 0;
            while(_loc5_ < param1.amount)
            {
               if(param2 == true && checkInventory(param1.type) == false)
               {
                  if(param3 == null)
                  {
                     return;
                  }
                  if(param4 != null)
                  {
                     param3(param4);
                  }
                  else
                  {
                     param3();
                  }
               }
               switch(param1.type)
               {
                  case "wpn":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,String(param1.itemData.id));
                     break;
                  case "set":
                     if(!Central.main.getMainChar().hasItem(InventoryData.TYPE_BODY_SET,String(param1.itemData.id)) && Central.main.getMainChar().getBodySet() != String(param1.itemData.id))
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,String(param1.itemData.id));
                     }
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
                     if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length < Data.INV_SPACE_ESSENCE)
                     {
                        Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,String(param1.itemData.id));
                     }
                     break;
                  case "skill":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,String(param1.itemData.id));
                     break;
                  case "hair":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_HAIR,String(param1.itemData.id));
                     break;
                  case "pet":
                     _loc6_ = Central.main.dataParser.parsePetData(param1.petdata);
                     Central.main.getMainChar().initStandbyPet(_loc6_,param1.petdata.swfName,param1.petdata.clsName);
                     Central.main.loadSwf(["swf/pets/" + param1.petdata.swfName + ".swf"],loadPetFinish,{"petdata":param1.petdata},Central.main.langLib.get(102));
                     break;
                  case "currency":
                     Central.main.addCurrency(param1.itemData.id);
               }
               _loc5_++;
            }
         }
         else
         {
            switch(param1.type)
            {
               case "xp":
                  Central.main.getMainChar().showLevelUp(Central.main.getMainChar().updateXP(param1.amount));
                  break;
               case "gold":
                  Central.main.getMainChar().updateGold(param1.amount);
                  break;
               case "fk":
                  Central.main.getMainChar().updateKunai(param1.amount);
                  break;
               case "token":
                  Central.main.account.balance = Central.main.account.getAccountBalance() + param1.amount;
                  break;
               case "tp":
                  Central.main.getMainChar().updateData(DBCharacterData.BLOODLINE,int(param1.amount) + int(Central.main.getMainChar().getData(DBCharacterData.BLOODLINE)));
            }
         }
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
      
      public static function addExpiryItem(param1:String) : void
      {
         var _loc2_:* = Central.main.itemPrototype(param1);
         var _loc3_:Array = param1.split("_");
         switch(_loc3_[0])
         {
            case "wpn":
               Central.main.getMainChar().addInventory(InventoryData.TYPE_WEAPON,_loc2_);
               break;
            case "back":
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BACK_ITEM,_loc2_);
               break;
            case "set":
               Central.main.getMainChar().addInventory(InventoryData.TYPE_BODY_SET,_loc2_);
               break;
            case "skill":
               Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,_loc2_);
               break;
            case "essence":
            case "item":
            case "material":
            case "hair":
         }
      }
      
      public static function removeExpiryItem(param1:String) : void
      {
         var _loc2_:String = Central.main.itemPrototype(param1);
         var _loc3_:Array = param1.split("_");
         switch(_loc3_[0])
         {
            case "wpn":
               Central.main.getMainChar().removeInventory(InventoryData.TYPE_WEAPON,_loc2_);
               break;
            case "back":
               Central.main.getMainChar().removeInventory(InventoryData.TYPE_BACK_ITEM,_loc2_);
               break;
            case "set":
               Central.main.getMainChar().removeInventory(InventoryData.TYPE_BODY_SET,_loc2_);
               break;
            case "skill":
               Central.main.getMainChar().removeInventory(InventoryData.TYPE_SKILL,_loc2_);
               Central.main.getMainChar().removeEquippedSkill(_loc2_);
               break;
            case "essence":
            case "item":
            case "material":
            case "hair":
         }
         if(param1.indexOf("pet") >= 0)
         {
            Central.main.getMainChar().removePet(_loc2_);
         }
      }
      
      public static function equipExpiryItem(param1:String) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:* = Central.main.itemPrototype(param1);
         var _loc4_:Array = param1.split("_");
         switch(_loc4_[0])
         {
            case "wpn":
               Central.main.getMainChar().setWeapon(_loc3_,_loc2_);
               break;
            case "back":
               Central.main.getMainChar().setBackItem(_loc3_,_loc2_);
               break;
            case "set":
            case "hair":
         }
      }
   }
}

