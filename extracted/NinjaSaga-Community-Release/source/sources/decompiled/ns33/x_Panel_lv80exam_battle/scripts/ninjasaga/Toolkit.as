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
         var _loc4_:MovieClip = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:String = null;
         var _loc11_:Object = null;
         var _loc12_:MovieClip = null;
         var _loc13_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc14_:int = 1;
         if(param1.indexOf("scratch") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"scratch",
               "crystal":0
            };
            _loc13_ = Central.main.getLib("scratch_card");
            _loc13_["txt"].text = "";
            _loc6_ = Central.main.langLib.get(1681)[51];
         }
         if(param1.indexOf("huntermaster") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"huntermaster",
               "crystal":0
            };
            _loc13_ = Central.main.getLib(param1);
            _loc6_ = Central.main.langLib.get(1662)[30];
         }
         if(param1.indexOf("emblem") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"emblem",
               "crystal":0
            };
            _loc13_ = Central.main.getLib("emblemIcon");
            _loc6_ = Central.main.langLib.get(1665)[22];
         }
         if(param1.indexOf("wpn") >= 0)
         {
            _loc8_ = "wpn";
            _loc5_ = Central.main.WEAPON_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getWeaponIcon(_loc5_.id,_loc13_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,param1);
         }
         if(param1.indexOf("set") >= 0)
         {
            _loc8_ = "set";
            _loc5_ = Central.main.BODY_SET_BOY[param1];
            if(_loc5_ == null)
            {
               _loc5_ = Central.main.BODY_SET_GIRL[param1];
            }
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getClothIcon(_loc5_.id,_loc13_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,param1);
         }
         if(param1.indexOf("back") >= 0)
         {
            _loc8_ = "back";
            _loc5_ = Central.main.BACK_ITEM_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getBackItemIcon(_loc5_.id,_loc13_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,param1);
         }
         if(param1.indexOf("hair") >= 0)
         {
            _loc8_ = "hair";
            _loc5_ = Central.main.HAIR_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getHairIcon(_loc5_.id,_loc13_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_HAIR,param1);
         }
         if(param1.indexOf("item") >= 0 || param1.indexOf("material") >= 0)
         {
            _loc5_ = Central.main.ITEM_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            if(_loc5_)
            {
               _loc8_ = "item";
               Item.getItemIcon(_loc5_.id,_loc13_);
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,param1);
            }
            if(!_loc5_)
            {
               _loc5_ = Central.main.ESSENCE_DATA.find(param1);
               if(_loc5_)
               {
                  _loc8_ = "essence";
                  Item.getEssenceIcon(_loc5_.id,_loc13_);
                  _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,param1);
               }
            }
            if(!_loc5_)
            {
               _loc9_ = [];
               _loc9_ = param1.split("_");
               param1 = _loc9_[0];
               _loc5_ = Central.main.CURRENCY_DATA.find(param1);
               if(_loc5_)
               {
                  _loc8_ = "currency";
                  if(String(param1).indexOf("item741") >= 0 || String(param1).indexOf("item742") >= 0)
                  {
                     _loc13_ = Central.main.getLib("item_741");
                     if(_loc9_[1] != null)
                     {
                        _loc7_ = int(_loc9_[1]);
                        _loc13_.txt.text = _loc7_;
                     }
                     _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
                  else
                  {
                     Item.getCurrencyIcon(_loc5_.id,_loc13_);
                     _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
               }
            }
            if(!_loc5_)
            {
               if(param1.indexOf("material") >= 0)
               {
                  _loc10_ = String(param1).replace("material","item");
               }
               else
               {
                  _loc10_ = param1;
               }
               _loc5_ = Central.main.MATERIAL_DATA.find(_loc10_);
               if(_loc5_)
               {
                  _loc8_ = "material";
                  Item.getMaterialIcon(_loc5_.id,_loc13_);
                  _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,_loc10_);
               }
            }
         }
         if(param1.indexOf("skill") >= 0)
         {
            if(int(param1.replace("skill","")) >= 3500)
            {
               _loc8_ = "senjutsu";
               _loc5_ = Central.main.SENJUTSU_SKILL_DATA["senjutsu_" + param1];
               if(Central.main.dataFilter(_loc5_) == false)
               {
                  return null;
               }
               _loc13_ = Central.main.getLib(_loc5_.swf_name);
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SENJUTSU,"senjutsu_" + _loc5_.skill_id);
            }
            else
            {
               _loc8_ = "skill";
               _loc5_ = Central.main.SKILL_DATA[param1];
               if(Central.main.dataFilter(_loc5_) == false)
               {
                  return null;
               }
               _loc13_ = Central.main.getLib(_loc5_.swfName);
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc5_.id);
            }
         }
         if(param1.indexOf("pet") >= 0)
         {
            _loc8_ = "pet";
            _loc11_ = Central.main.PET_DATA.find(param1);
            if(_loc11_)
            {
               _loc5_ = _loc11_;
            }
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            _loc4_ = new MovieClip();
            _loc12_ = Central.main.getLib("LoadingMc");
            _loc12_.x = 90;
            _loc12_.y = 100;
            _loc4_.addChild(_loc12_);
            Item.getPetModel(_loc5_.id,_loc4_);
            Item.getPetIcon(_loc5_,_loc13_);
            _loc6_ = "<b>" + _loc5_.name + "</b><br>(" + Central.main.langLib.titleTxt(TitleData.PETS) + ")<br><br>" + _loc5_.description;
         }
         if(param1.indexOf("fk") >= 0)
         {
            _loc8_ = "fk";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("Item_fk");
            _loc13_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.KUNAI) + " x " + _loc7_;
         }
         if(param1.indexOf("friendshipkunai") >= 0)
         {
            _loc8_ = "friendshipkunai";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("FriendshipKunaiIcon");
            _loc13_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.KUNAI) + " x " + _loc7_;
         }
         if(param1.indexOf("gold") >= 0)
         {
            _loc8_ = "gold";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("GoldIcon");
            _loc13_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.GOLD) + " x " + _loc7_;
         }
         if(param1.indexOf("token") >= 0)
         {
            _loc8_ = "token";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("TokenIcon");
            _loc13_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.TOKEN) + " x " + _loc7_;
         }
         if(param1.indexOf("tp") >= 0)
         {
            _loc8_ = "tp";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("TPIcon");
            _loc13_.txt.text = _loc7_;
            _loc6_ = "TP" + " x " + _loc7_;
         }
         if(param1.indexOf("xp") >= 0)
         {
            _loc8_ = "xp";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc14_ = _loc7_;
            _loc13_ = Central.main.getLib("Item_xp");
            _loc13_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.XP) + " x " + _loc7_;
         }
         if(_loc8_ == null)
         {
            Out.error("Toolkit :: getDisplayData :: ","type not found :: " + param1);
         }
         if(_loc5_.crystal == null)
         {
            _loc5_.crystal = _loc5_.token;
         }
         if(_loc8_ == "fk" || _loc8_ == "xp")
         {
            _loc13_.x = -50;
            _loc13_.y = -100;
            _loc13_.height = _loc13_.width = 120;
         }
         return {
            "mc":_loc13_,
            "mcFullBody":_loc4_,
            "itemData":_loc5_,
            "type":_loc8_,
            "tooltip":_loc6_,
            "amount":_loc14_,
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
         var _loc5_:DBCharacter = null;
         var _loc6_:int = 0;
         if(param1.type != "xp" && param1.type != "gold" && param1.type != "fk" && param1.type != "token" && param1.type != "tp")
         {
            _loc6_ = 0;
            while(_loc6_ < param1.amount)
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
                     _loc5_ = Central.main.dataParser.parsePetData(param1.petdata);
                     Central.main.getMainChar().initStandbyPet(_loc5_,param1.petdata.swfName,param1.petdata.clsName);
                     Central.main.loadSwf(["swf/pets/" + param1.petdata.swfName + ".swf"],loadPetFinish,{"petdata":param1.petdata},Central.main.langLib.get(102));
                     break;
                  case "currency":
                     Central.main.addCurrency(param1.itemData.id);
               }
               _loc6_++;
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

