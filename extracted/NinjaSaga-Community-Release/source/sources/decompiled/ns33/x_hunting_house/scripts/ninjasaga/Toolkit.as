package ninjasaga
{
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.*;
   import flash.events.*;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Formula;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   import ninjasaga.dbclass.DBCharacter;
   
   public class Toolkit
   {
      
      private static var loadPetSwfNow:Boolean = false;
      
      private static var loadPetSwf:Array = [];
      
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
      
      public static function hasItem(param1:String) : Boolean
      {
         var _loc2_:Object = null;
         var _loc3_:String = "";
         if(param1.indexOf("wpn") >= 0)
         {
            _loc3_ = InventoryData.TYPE_WEAPON;
         }
         else if(param1.indexOf("back") >= 0)
         {
            _loc3_ = InventoryData.TYPE_BACK_ITEM;
         }
         else if(param1.indexOf("set") >= 0)
         {
            _loc3_ = InventoryData.TYPE_BODY_SET;
         }
         else if(param1.indexOf("item") >= 0)
         {
            _loc2_ = Toolkit.getDisplayData(param1);
            if(_loc2_.type == "item")
            {
               _loc3_ = InventoryData.TYPE_ITEM;
            }
            else if(_loc2_.type == "essence")
            {
               _loc3_ = InventoryData.TYPE_ESSENCE;
            }
            else if(_loc2_.type == "material")
            {
               _loc3_ = InventoryData.TYPE_MATERIAL;
            }
            else if(_loc2_.type == "currency")
            {
               _loc3_ = InventoryData.TYPE_CURRENCY;
            }
         }
         else if(param1.indexOf("pet") >= 0)
         {
            _loc3_ = InventoryData.TYPE_PET;
         }
         else if(param1.indexOf("hair") >= 0)
         {
            _loc3_ = InventoryData.TYPE_HAIR;
         }
         else if(param1.indexOf("skill") >= 0)
         {
            _loc3_ = InventoryData.TYPE_SKILL;
         }
         else if(param1.indexOf("ascy") >= 0)
         {
            _loc3_ = InventoryData.TYPE_ACCESSORY;
         }
         if(_loc3_ == "")
         {
            return false;
         }
         return Central.main.getMainChar().hasItem(_loc3_,param1,true);
      }
      
      public static function getItemCount(param1:String) : int
      {
         var _loc2_:Object = null;
         var _loc3_:String = "";
         if(param1.indexOf("wpn") >= 0)
         {
            _loc3_ = InventoryData.TYPE_WEAPON;
         }
         else if(param1.indexOf("back") >= 0)
         {
            _loc3_ = InventoryData.TYPE_BACK_ITEM;
         }
         else if(param1.indexOf("set") >= 0)
         {
            _loc3_ = InventoryData.TYPE_BODY_SET;
         }
         else if(param1.indexOf("item") >= 0)
         {
            _loc2_ = Toolkit.getDisplayData(param1);
            if(_loc2_.type == "item")
            {
               _loc3_ = InventoryData.TYPE_ITEM;
            }
            else if(_loc2_.type == "essence")
            {
               _loc3_ = InventoryData.TYPE_ESSENCE;
            }
            else if(_loc2_.type == "material")
            {
               _loc3_ = InventoryData.TYPE_MATERIAL;
            }
            else if(_loc2_.type == "currency")
            {
               _loc3_ = InventoryData.TYPE_CURRENCY;
            }
         }
         else if(param1.indexOf("pet") >= 0)
         {
            _loc3_ = InventoryData.TYPE_PET;
         }
         else if(param1.indexOf("hair") >= 0)
         {
            _loc3_ = InventoryData.TYPE_HAIR;
         }
         else if(param1.indexOf("skill") >= 0)
         {
            _loc3_ = InventoryData.TYPE_SKILL;
         }
         else if(param1.indexOf("acsy") >= 0)
         {
            _loc3_ = InventoryData.TYPE_ACCESSORY;
         }
         if(_loc3_ == "")
         {
            return 0;
         }
         return Central.main.getMainChar().getItemCount(_loc3_,param1);
      }
      
      public static function getDisplayData(param1:String, param2:Object = null) : Object
      {
         var _loc3_:MovieClip = null;
         var _loc4_:MovieClip = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:Array = null;
         var _loc11_:String = null;
         var _loc12_:Object = null;
         var _loc13_:MovieClip = null;
         var _loc14_:int = 0;
         var _loc15_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc16_:int = 1;
         var _loc17_:int = 0;
         if(param1.indexOf("mgt") >= 0)
         {
            _loc8_ = "mgt";
            _loc5_ = {
               "id":param1,
               "crystal":0
            };
            _loc15_ = Central.main.getLib(param1.replace("mgt","MGT_"));
            _loc15_.width = 125;
            _loc15_.height = 125;
            _loc15_.x = -_loc15_.width / 2 * 0.8;
            _loc15_.y = -_loc15_.height * 0.81;
            if(_loc15_["txt"])
            {
               _loc15_["txt"].text = "";
            }
            _loc6_ = "";
         }
         if(param1.indexOf("scratch") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"scratch",
               "crystal":0
            };
            _loc15_ = Central.main.getLib("scratch_card");
            _loc15_["txt"].text = "";
            _loc6_ = Central.main.langLib.get(1681)[51];
         }
         if(param1.indexOf("huntermaster") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"huntermaster",
               "crystal":0
            };
            _loc15_ = Central.main.getLib(param1);
            _loc6_ = Central.main.langLib.get(1662)[30];
         }
         if(param1.indexOf("emblem") >= 0)
         {
            _loc8_ = "dummy";
            _loc5_ = {
               "id":"emblem",
               "crystal":0
            };
            _loc15_ = Central.main.getLib("emblemIcon");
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
            Item.getWeaponIcon(_loc5_.id,_loc15_);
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
            Item.getClothIcon(_loc5_.id,_loc15_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,param1);
         }
         if(param1.indexOf("acsy") >= 0)
         {
            _loc8_ = "acsy";
            _loc5_ = Central.main.ACCESSORY_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getAccessoryIcon(_loc5_.id,_loc15_);
            _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ACCESSORY,param1);
         }
         if(param1.indexOf("back") >= 0)
         {
            _loc8_ = "back";
            _loc5_ = Central.main.BACK_ITEM_DATA.find(param1);
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            Item.getBackItemIcon(_loc5_.id,_loc15_);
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
            Item.getHairIcon(_loc5_.id,_loc15_);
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
               Item.getItemIcon(_loc5_.id,_loc15_);
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,param1);
            }
            if(!_loc5_)
            {
               _loc5_ = Central.main.ESSENCE_DATA.find(param1);
               if(_loc5_)
               {
                  _loc8_ = "essence";
                  Item.getEssenceIcon(_loc5_.id,_loc15_);
                  _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,param1);
               }
            }
            if(!_loc5_)
            {
               _loc10_ = [];
               _loc10_ = param1.split("_");
               param1 = _loc10_[0];
               _loc5_ = Central.main.CURRENCY_DATA.find(param1);
               if(_loc5_)
               {
                  _loc8_ = "currency";
                  if(String(param1).indexOf("item741") >= 0 || String(param1).indexOf("item742") >= 0)
                  {
                     _loc15_ = Central.main.getLib("item_741");
                     if(_loc10_[1] != null)
                     {
                        _loc7_ = int(_loc10_[1]);
                        _loc15_.txt.text = _loc7_;
                     }
                     _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
                  else
                  {
                     Item.getCurrencyIcon(_loc5_.id,_loc15_);
                     _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CURRENCY,param1);
                  }
               }
            }
            if(!_loc5_)
            {
               if(param1.indexOf("material") >= 0)
               {
                  _loc11_ = String(param1).replace("material","item");
               }
               else
               {
                  _loc11_ = param1;
               }
               _loc5_ = Central.main.MATERIAL_DATA.find(_loc11_);
               if(_loc5_)
               {
                  _loc8_ = "material";
                  Item.getMaterialIcon(_loc5_.id,_loc15_);
                  _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,_loc11_);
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
               _loc15_ = Central.main.getLib(_loc5_.swf_name);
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
               _loc15_ = Central.main.getLib(_loc5_.swfName);
               _loc6_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc5_.id);
            }
         }
         if(param1.indexOf("pet") >= 0)
         {
            _loc8_ = "pet";
            _loc12_ = Central.main.PET_DATA.find(param1);
            if(_loc12_)
            {
               _loc5_ = _loc12_;
            }
            if(Central.main.dataFilter(_loc5_) == false)
            {
               return null;
            }
            _loc4_ = new MovieClip();
            _loc13_ = Central.main.getLib("LoadingMc");
            _loc13_.x = 90;
            _loc13_.y = 100;
            _loc4_.addChild(_loc13_);
            Item.getPetModel(_loc5_.id,_loc4_);
            Item.getPetIcon(_loc5_,_loc15_);
            _loc6_ = "<b>" + _loc5_.name + "</b><br>(" + Central.main.langLib.titleTxt(TitleData.PETS) + ")<br><br>" + _loc5_.description;
         }
         if(param1.indexOf("friendshipkunai") >= 0 || param1.indexOf("fk") >= 0)
         {
            _loc8_ = "friendshipkunai";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("FriendshipKunaiIcon");
            _loc15_.txt.text = _loc7_;
            _loc6_ = Central.main.langLib.titleTxt(TitleData.KUNAI) + " x " + _loc7_;
         }
         if(param1.indexOf("gold") >= 0)
         {
            _loc8_ = "gold";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("GoldIcon");
            _loc15_.txt.text = _loc7_;
            _loc14_ = 5;
            if(_loc15_.txt.text.length > _loc14_)
            {
               _loc15_.txt.text = _loc15_.txt.text.replace(/[0-9][0-9][0-9]$/,"k");
            }
            if(_loc15_.txt.text.length > _loc14_)
            {
               _loc15_.txt.text = _loc15_.txt.text.replace(/[0-9][0-9][0-9]k$/,"m");
            }
            if(_loc15_.txt.text.length > _loc14_)
            {
               _loc15_.txt.text = _loc15_.txt.text.replace(/[0-9][0-9][0-9]m$/,"b");
            }
            if(_loc7_ > 0)
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.GOLD) + " x " + _loc7_;
            }
            else
            {
               _loc15_.txt.text = "";
               _loc6_ = Central.main.langLib.titleTxt(TitleData.GOLD);
            }
         }
         if(param1.indexOf("token") >= 0)
         {
            _loc8_ = "token";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("TokenIcon");
            _loc15_.txt.text = _loc7_;
            if(_loc7_ > 0)
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.TOKEN) + " x " + _loc7_;
            }
            else
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.TOKEN);
               _loc15_.txt.text = "";
            }
         }
         if(param1.indexOf("MCoin") >= 0)
         {
            _loc8_ = "MCoin";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("MCoinIcon");
            _loc15_.txt.text = _loc7_;
            if(_loc7_ > 0)
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.MCOIN) + " x " + _loc7_;
            }
            else
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.MCOIN);
               _loc15_.txt.text = "";
            }
         }
         if(param1.indexOf("tp") >= 0)
         {
            _loc8_ = "tp";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("TPIcon");
            _loc15_.txt.text = _loc7_;
            if(_loc7_ > 0)
            {
               _loc6_ = "TP" + " x " + _loc7_;
            }
            else
            {
               _loc6_ = "TP";
               _loc15_.txt.text = "";
            }
         }
         if(param1.indexOf("sp") >= 0)
         {
            _loc8_ = "sp";
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("SPIcon");
            _loc15_.txt.text = _loc7_;
            if(_loc7_ > 0)
            {
               _loc6_ = "SP" + " x " + _loc7_;
            }
            else
            {
               _loc6_ = "SP";
               _loc15_.txt.text = "";
            }
         }
         if(param1.indexOf("xp") >= 0)
         {
            _loc8_ = "xp";
            if(param1.indexOf("%") >= 0)
            {
               _loc9_ = param1.replace("%","");
               _loc17_ = int(_loc9_.replace(_loc8_,""));
               param1 = "xp" + (Formula.getXpByLv(Central.main.getMainChar().getLevel() + 1) - Formula.getXpByLv(Central.main.getMainChar().getLevel())) * _loc17_ / 100;
            }
            _loc7_ = Number(param1.replace(_loc8_,""));
            _loc5_ = {"id":_loc8_};
            _loc16_ = _loc7_;
            _loc15_ = Central.main.getLib("XPIcon");
            _loc15_.txt.text = _loc17_ > 0 ? _loc17_ + "%" : _loc7_;
            if(_loc7_ > 0)
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.XP) + " x " + _loc7_;
            }
            else
            {
               _loc6_ = Central.main.langLib.titleTxt(TitleData.XP);
               _loc15_.txt.text = "";
            }
         }
         if(_loc8_ == null)
         {
            Out.error("Toolkit :: getDisplayData :: ","type not found :: " + param1);
         }
         if(_loc5_.crystal == null)
         {
            _loc5_.crystal = _loc5_.token;
         }
         if(_loc8_ == "fk")
         {
            _loc15_.x = -50;
            _loc15_.y = -100;
            _loc15_.height = _loc15_.width = 120;
         }
         return {
            "mc":_loc15_,
            "mcFullBody":_loc4_,
            "itemData":_loc5_,
            "type":_loc8_,
            "tooltip":_loc6_,
            "amount":_loc16_,
            "petdata":param2
         };
      }
      
      public static function addInventoryByArray(param1:Array, param2:Array = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         while(_loc9_ < param1.length)
         {
            _loc3_ = param1[_loc9_].split("_");
            _loc4_ = _loc3_[0];
            _loc5_ = _loc3_.length > 1 ? int(_loc3_[1]) : 1;
            _loc6_ = Toolkit.getDisplayData(_loc4_);
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               if(_loc4_.indexOf("pet") >= 0)
               {
                  _loc8_ = 0;
                  while(_loc8_ < param2.length)
                  {
                     if("pet" + param2[_loc8_].petId == _loc4_)
                     {
                        _loc6_.petdata = param2[_loc8_];
                        param2.splice(_loc8_,1);
                        break;
                     }
                     _loc8_++;
                  }
               }
               Toolkit.DisplayDataAddInventory(_loc6_);
               _loc7_++;
            }
            _loc9_++;
         }
      }
      
      public static function removeInventoryByArray(param1:Array, param2:Array = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         while(_loc9_ < param1.length)
         {
            _loc3_ = param1[_loc9_].split("_");
            _loc4_ = _loc3_[0];
            _loc5_ = _loc3_.length > 1 ? int(_loc3_[1]) : 1;
            _loc6_ = Toolkit.getDisplayData(_loc4_);
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               if(_loc4_.indexOf("pet") >= 0)
               {
                  _loc8_ = 0;
                  while(_loc8_ < param2.length)
                  {
                     if("pet" + param2[_loc8_].petId == _loc4_)
                     {
                        _loc6_.petdata = param2[_loc8_];
                        param2.splice(_loc8_,1);
                        break;
                     }
                     _loc8_++;
                  }
               }
               switch(_loc6_.type)
               {
                  case "wpn":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_WEAPON,_loc4_);
                     break;
                  case "back":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BACK_ITEM,_loc4_);
                     break;
                  case "set":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_BODY_SET,_loc4_);
                     break;
                  case "skill":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_SKILL,_loc4_);
                     Central.main.getMainChar().removeEquippedSkill(_loc4_);
                     break;
                  case "essence":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,_loc4_);
                     break;
                  case "item":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ITEM,_loc4_);
                     break;
                  case "material":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_MATERIAL,_loc4_);
                     break;
                  case "currency":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_CURRENCY,_loc4_);
                     break;
                  case "hair":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_HAIR,_loc4_);
                     break;
                  case "pet":
                     Central.main.getMainChar().removePet(_loc4_);
                     break;
                  case "ascy":
                     Central.main.getMainChar().removeInventory(InventoryData.TYPE_ACCESSORY,_loc4_);
               }
               _loc7_++;
            }
            _loc9_++;
         }
      }
      
      public static function checkInventoryByArray(param1:Array) : Boolean
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:int = 0;
         while(_loc8_ < param1.length)
         {
            if(param1[_loc8_].indexOf("item") >= 0)
            {
               _loc4_ = param1[_loc8_].split("_")[0];
               param1[_loc8_] = param1[_loc8_].replace("item",Toolkit.getDisplayData(_loc4_).type);
            }
            _loc8_++;
         }
         var _loc9_:Object = {};
         for each(_loc2_ in param1)
         {
            _loc5_ = _loc2_.split("_");
            _loc6_ = _loc5_.length > 1 ? int(_loc5_[1]) : 1;
            _loc7_ = _loc5_[0].replace(/[0-9]*$/,"");
            if(!_loc9_[_loc7_])
            {
               _loc9_[_loc7_] = 0;
            }
            _loc9_[_loc7_] += _loc6_;
         }
         for(_loc3_ in _loc9_)
         {
            if(!Toolkit.checkInventory(_loc3_,_loc9_[_loc3_]))
            {
               return false;
            }
         }
         return true;
      }
      
      public static function checkInventory(param1:String = "wpn,set,back,item,material,essence,pet", param2:int = 1) : Boolean
      {
         var _loc3_:Array = param1.split(",");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            switch(_loc3_[_loc4_])
            {
               case "wpn":
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_WEAPON).length + param2 + 1 > Data.INV_SPACE_WEAPON)
                  {
                     return false;
                  }
                  break;
               case "ascy":
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ACCESSORY).length + param2 + 1 > Data.INV_SPACE_ACCESSORY)
                  {
                     return false;
                  }
                  break;
               case "set":
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BODY_SET).length + param2 + 1 > Data.INV_SPACE_BODYSET)
                  {
                     return false;
                  }
                  break;
               case "back":
                  if(Central.main.getMainChar().getBackItem() != "")
                  {
                     if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + param2 + 1 > Data.INV_SPACE_BACKITEM)
                     {
                        return false;
                     }
                  }
                  else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_BACK_ITEM).length + param2 > Data.INV_SPACE_BACKITEM)
                  {
                     return false;
                  }
                  break;
               case "item":
                  if(Account.getAccountType() == Account.FREE)
                  {
                     if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + param2 > Data.INV_SPACE_FREE)
                     {
                        return false;
                     }
                  }
                  else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ITEM).length + param2 > Data.INV_SPACE_PREMIUM)
                  {
                     return false;
                  }
                  break;
               case "material":
                  if(Account.getAccountType() == Account.PREMIUM)
                  {
                     if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + param2 > Data.INV_SPACE_MATERIAL_PREMIUM)
                     {
                        return false;
                     }
                  }
                  else if(Central.main.getMainChar().getInventory(InventoryData.TYPE_MATERIAL).length + param2 > Data.INV_SPACE_MATERIAL_FREE)
                  {
                     return false;
                  }
                  break;
               case "essence":
                  if(Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE).length + param2 > Data.INV_SPACE_ESSENCE)
                  {
                     return false;
                  }
                  break;
               case "pet":
                  if(Central.main.getMainChar().pets.length + param2 > Data.INV_PETS_MAXNUM)
                  {
                     return false;
                  }
            }
            _loc4_++;
         }
         return true;
      }
      
      public static function DisplayDataAddInventory(param1:Object, param2:Boolean = false, param3:Function = null, param4:Object = null) : void
      {
         var _loc5_:DBCharacter = null;
         var _loc6_:int = 0;
         if(param1.type != "xp" && param1.type != "gold" && param1.type != "fk" && param1.type != "token" && param1.type != "tp" && param1.type != "sp")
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
                  case "acsy":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_ACCESSORY,String(param1.itemData.id));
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
                  case "currency":
                     Central.main.getMainChar().addInventory(InventoryData.TYPE_CURRENCY,String(param1.itemData.id));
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
                     if(!Toolkit.loadPetSwfNow)
                     {
                        Toolkit.loadPetSwfNow = true;
                        Central.main.loadSwf(["swf/pets/" + param1.petdata.swfName + ".swf"],loadPetFinish,{"petdata":param1.petdata},Central.main.langLib.get(102));
                     }
                     else
                     {
                        Toolkit.loadPetSwf.push([["swf/pets/" + param1.petdata.swfName + ".swf"],{"petdata":param1.petdata}]);
                     }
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
                  break;
               case "sp":
                  Central.main.getMainChar().updateData(DBCharacterData.SENJUTSU_SS,int(param1.amount) + int(Central.main.getMainChar().getData(DBCharacterData.SENJUTSU_SS)));
            }
         }
      }
      
      private static function loadPetFinish(param1:Object = null, param2:Object = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:Array = null;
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
         if(Toolkit.loadPetSwf.length > 0)
         {
            _loc5_ = Toolkit.loadPetSwf.shift();
            Central.main.loadSwf(_loc5_[0],loadPetFinish,_loc5_[1],Central.main.langLib.get(102));
         }
         else
         {
            Toolkit.loadPetSwfNow = false;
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
            case "currency":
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
      
      public static function getItemType(param1:String) : String
      {
         if(param1.indexOf("wpn") >= 0)
         {
            return InventoryData.TYPE_WEAPON;
         }
         if(param1.indexOf("back") >= 0)
         {
            return InventoryData.TYPE_BACK_ITEM;
         }
         if(param1.indexOf("hair") >= 0)
         {
            return InventoryData.TYPE_HAIR;
         }
         if(param1.indexOf("set") >= 0)
         {
            return InventoryData.TYPE_BODY_SET;
         }
         if(param1.indexOf("acsy") >= 0)
         {
            return InventoryData.TYPE_ACCESSORY;
         }
         return "";
      }
      
      public static function getItemDataByID(param1:String) : Object
      {
         var _loc2_:String = Toolkit.getItemType(param1);
         switch(_loc2_)
         {
            case InventoryData.TYPE_WEAPON:
               return Central.main.WEAPON_DATA.find(param1);
            case InventoryData.TYPE_BACK_ITEM:
               return Central.main.BACK_ITEM_DATA.find(param1);
            case InventoryData.TYPE_HAIR:
               return Central.main.HAIR_DATA.find(param1);
            case InventoryData.TYPE_BODY_SET:
               return Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY[param1] : Central.main.BODY_SET_GIRL[param1];
            case InventoryData.TYPE_ACCESSORY:
               return Central.main.ACCESSORY_DATA.find(param1);
            default:
               return null;
         }
      }
      
      public static function getIDBySubData(param1:String, param2:String, param3:HashMap) : String
      {
         var _loc4_:Array = param3.getKeySet();
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            if(param3.find(_loc4_[_loc5_])[param1] == param2)
            {
               return param3.find(_loc4_[_loc5_]).id;
            }
            _loc5_++;
         }
         return "";
      }
   }
}

