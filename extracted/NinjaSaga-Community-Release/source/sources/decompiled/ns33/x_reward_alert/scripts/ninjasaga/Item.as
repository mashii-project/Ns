package ninjasaga
{
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import ninjasaga.data.PetData;
   import ninjasaga.data.TooltipData;
   
   public class Item
   {
      
      private static var itemList:Object = new Object();
      
      private var itemSwf:MovieClip;
      
      public var itemId:String;
      
      public function Item(param1:String)
      {
         super();
         this.itemId = param1;
      }
      
      public static function setItem(param1:Item) : void
      {
         itemList[param1.itemId] = param1;
      }
      
      public static function getItem(param1:String) : Item
      {
         return itemList[param1];
      }
      
      public static function hasItem(param1:String) : Boolean
      {
         var _loc2_:Item = itemList[param1];
         if(_loc2_ != null)
         {
            return true;
         }
         return false;
      }
      
      public static function getWeaponIcon(param1:String, param2:MovieClip) : void
      {
         var _loc3_:String = "swf/items/" + Central.main.WEAPON_DATA.find(param1).swfName + ".swf";
         new IconLoader(_loc3_,param2);
      }
      
      public static function getClothIcon(param1:String, param2:MovieClip) : void
      {
         var _loc3_:Object = null;
         var _loc4_:String = null;
         if(param1 == "set1")
         {
            _loc3_ = Central.main.getMainChar().getGender() == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
         }
         else
         {
            _loc3_ = Central.main.BODY_SET_BOY;
            if(_loc3_[param1] == null)
            {
               _loc3_ = Central.main.BODY_SET_GIRL;
            }
         }
         if(_loc3_[param1])
         {
            _loc4_ = "swf/items/" + _loc3_[param1].swfName + ".swf";
            new IconLoader(_loc4_,param2);
         }
         else
         {
            Out.error("Item","getClothIcon :: item not found >> -" + param1 + "-");
         }
      }
      
      public static function getBackItemIcon(param1:String, param2:MovieClip) : void
      {
         var _loc3_:String = "swf/items/" + Central.main.BACK_ITEM_DATA.find(param1).swfName + ".swf";
         new IconLoader(_loc3_,param2);
      }
      
      public static function getHairIcon(param1:String, param2:MovieClip) : void
      {
         var _loc3_:String = "swf/items/hair_" + Central.main.HAIR_DATA.find(param1).swfName + ".swf";
         new IconLoader(_loc3_,param2);
      }
      
      public static function getItemIcon(param1:String, param2:MovieClip) : void
      {
         GF.removeAllChild(param2);
         var _loc3_:String = Central.main.ITEM_DATA.find(param1).swfName;
         param2.addChild(Central.main.getLib(_loc3_));
      }
      
      public static function getEssenceIcon(param1:String, param2:MovieClip) : void
      {
         var _loc4_:String = null;
         var _loc3_:Object = Central.main.ESSENCE_DATA.find(param1);
         _loc4_ = _loc3_.swfName;
         if(_loc4_)
         {
            GF.removeAllChild(param2);
            param2.addChild(Central.main.getLib(_loc4_));
         }
      }
      
      public static function getMaterialIcon(param1:String, param2:MovieClip) : void
      {
         var _loc4_:String = null;
         var _loc3_:Object = Central.main.MATERIAL_DATA.find(param1);
         _loc4_ = _loc3_.swfName;
         if(_loc4_)
         {
            GF.removeAllChild(param2);
            param2.addChild(Central.main.getLib(_loc4_));
         }
      }
      
      public static function getWeaponModel(param1:String, param2:MovieClip, param3:Function = null) : void
      {
         var _loc4_:String = "swf/items/" + Central.main.WEAPON_DATA.find(param1).swfName + ".swf";
         new ModelLoader(_loc4_,"weapon",param1,param2,param3);
      }
      
      public static function getBackItemModel(param1:String, param2:MovieClip, param3:Function = null) : void
      {
         var _loc4_:String = "swf/items/" + Central.main.BACK_ITEM_DATA.find(param1).swfName + ".swf";
         new ModelLoader(_loc4_,"back_item",param1,param2,param3);
      }
      
      public static function getBodySetModel(param1:uint, param2:String, param3:MovieClip, param4:Function = null) : void
      {
         var _loc6_:String = null;
         var _loc5_:Object = param1 == 0 ? Central.main.BODY_SET_BOY : Central.main.BODY_SET_GIRL;
         if(_loc5_[param2])
         {
            _loc6_ = "swf/items/" + _loc5_[param2].swfName + ".swf";
            new ModelLoader(_loc6_,"icon",param2,param3,param4);
         }
      }
      
      public static function getPetModel(param1:String, param2:MovieClip, param3:Function = null) : void
      {
         var _loc5_:String = null;
         var _loc4_:Array = PetData.petDataArr;
         var _loc6_:uint = 0;
         while(_loc6_ < _loc4_.length)
         {
            if(uint(param1) == _loc4_[_loc6_].id && _loc4_[_loc6_].swfName != null)
            {
               _loc5_ = _loc4_[_loc6_].swfName;
               break;
            }
            _loc6_++;
         }
         var _loc7_:String = "swf/pets/" + _loc5_ + ".swf";
         new ModelLoader(_loc7_,"StaticFullBody",param1,param2,param3);
      }
      
      public static function getDisplayData(param1:String) : Object
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc9_:* = undefined;
         var _loc10_:String = null;
         var _loc11_:Array = null;
         var _loc12_:String = null;
         var _loc2_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc3_:MovieClip = Central.main.getLib("LoadingMc");
         var _loc8_:Array = PetData.petDataArr;
         if(param1 == "emblem")
         {
            _loc7_ = "emblem";
            _loc4_ = new Object();
            GF.removeAllChild(_loc2_);
            _loc2_ = Central.main.getLib("emblemIcon");
            _loc5_ = Central.main.langLib.get(307);
         }
         else if(param1.indexOf("trainslot") >= 0)
         {
            _loc7_ = "trainslot";
            _loc4_ = new Object();
            GF.removeAllChild(_loc2_);
            _loc2_ = Central.main.getLib("trainSlotIcon");
            _loc5_ = "";
         }
         else if(param1.indexOf("gold") >= 0)
         {
            _loc7_ = "gold";
            _loc4_ = new Object();
            GF.removeAllChild(_loc2_);
            _loc2_ = Central.main.getLib("GoldIcon");
            _loc2_["txt"].text = String(param1).replace(_loc7_,"");
            _loc5_ = String(param1).replace(_loc7_,"") + " " + Central.main.langLib.get(1389);
            _loc4_.name = _loc5_;
         }
         else if(param1.indexOf("token") >= 0)
         {
            _loc7_ = "token";
            _loc4_ = new Object();
            GF.removeAllChild(_loc2_);
            _loc2_ = Central.main.getLib("TokenIcon");
            _loc2_["txt"].text = String(param1).replace(_loc7_,"");
            _loc5_ = String(param1).replace(_loc7_,"") + " " + Central.main.langLib.get(1390);
            _loc4_.name = _loc5_;
         }
         else if(param1.indexOf("wpn") >= 0)
         {
            _loc7_ = "wpn";
            _loc4_ = Central.main.WEAPON_DATA.find(param1);
            getWeaponIcon(_loc4_.id,_loc2_);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_WEAPON,param1);
         }
         else if(param1.indexOf("set") >= 0)
         {
            _loc7_ = "set";
            _loc4_ = Central.main.BODY_SET_BOY[param1];
            if(_loc4_ == null)
            {
               _loc4_ = Central.main.BODY_SET_GIRL[param1];
            }
            getClothIcon(_loc4_.id,_loc2_);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_CLOTHING,param1);
         }
         else if(param1.indexOf("back") >= 0)
         {
            _loc7_ = "back";
            _loc4_ = Central.main.BACK_ITEM_DATA.find(param1);
            getBackItemIcon(_loc4_.id,_loc2_);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_BACKITEM,param1);
         }
         else if(param1.indexOf("hair") >= 0)
         {
            _loc7_ = "hair";
            _loc4_ = Central.main.HAIR_DATA.find(param1);
            getHairIcon(_loc4_.id,_loc2_);
         }
         else if(param1.indexOf("item") >= 0)
         {
            _loc7_ = "item";
            trace(param1);
            _loc4_ = Central.main.ITEM_DATA.find(param1);
            if(_loc4_)
            {
               getItemIcon(_loc4_.id,_loc2_);
               _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ITEM,param1);
            }
            else
            {
               _loc4_ = Central.main.ESSENCE_DATA.find(param1);
               if(_loc4_)
               {
                  getEssenceIcon(_loc4_.id,_loc2_);
                  _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,param1);
               }
               else
               {
                  _loc4_ = Central.main.MATERIAL_DATA.find(param1);
                  if(_loc4_)
                  {
                     getMaterialIcon(_loc4_.id,_loc2_);
                     _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_MATERIAL,param1);
                  }
               }
            }
         }
         else if(param1.indexOf("petskill") >= 0)
         {
            _loc7_ = "petskill";
            _loc11_ = param1.split("_");
            _loc6_ = int(_loc11_[1]);
            for each(_loc9_ in _loc8_)
            {
               if(Number(_loc9_.id) == _loc6_ && _loc9_.swfName != null)
               {
                  _loc4_ = _loc9_;
                  _loc10_ = _loc9_.swfName;
                  break;
               }
            }
            _loc12_ = "swf/pets/" + _loc10_ + ".swf";
            new ModelLoader(_loc12_,"Skill_" + _loc11_[2],String(_loc6_),_loc2_);
         }
         else if(param1.indexOf("skill") >= 0)
         {
            _loc7_ = "skill";
            _loc4_ = Central.main.SKILL_DATA[param1];
            _loc2_ = Central.main.getLib(_loc4_.swfName);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,_loc4_.id);
         }
         else if(param1.indexOf("pet") >= 0)
         {
            _loc7_ = "pet";
            _loc6_ = Number(param1.replace("pet",""));
            for each(_loc9_ in _loc8_)
            {
               if(Number(_loc9_.id) == _loc6_)
               {
                  _loc4_ = _loc9_;
                  break;
               }
            }
            getPetModel(_loc4_.id,_loc3_);
            getPetIcon(_loc4_,_loc2_);
            _loc5_ = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_PET,String(_loc4_.id));
         }
         if(_loc7_ == null)
         {
         }
         if(_loc4_.crystal == null)
         {
            _loc4_.crystal = _loc4_.token;
         }
         return {
            "mc":_loc2_,
            "mcFullBody":_loc3_,
            "itemData":_loc4_,
            "type":_loc7_,
            "tooltip":_loc5_
         };
      }
      
      public static function getPetIcon(param1:Object, param2:MovieClip) : void
      {
         var _loc3_:String = "swf/pets/" + param1.swfName + ".swf";
         trace("path:" + _loc3_);
         new IconLoader(_loc3_,param2);
      }
      
      public function setSwf(param1:MovieClip) : void
      {
         this.itemSwf = param1;
      }
      
      public function getAsset(param1:String) : MovieClip
      {
         var _clsName:String = param1;
         var cls:Class = null;
         try
         {
            cls = Class(this.itemSwf.loaderInfo.applicationDomain.getDefinition(_clsName));
         }
         catch(e:Error)
         {
            Out.error("Item",_clsName + " not found :: " + e.message);
         }
         if(cls == null)
         {
            return null;
         }
         return MovieClip(new cls());
      }
   }
}

import com.utils.GF;
import flash.display.MovieClip;
import ninjasaga.Central;

class IconLoader
{
   
   private var holder:MovieClip;
   
   public function IconLoader(param1:String, param2:MovieClip)
   {
      super();
      this.holder = param2;
      Central.main.dynamicLoad(param1,this.loadCallback);
   }
   
   private function loadCallback(param1:MovieClip) : void
   {
      GF.removeAllChild(this.holder);
      var _loc2_:MovieClip = GF.getAsset(param1,"icon");
      if(_loc2_)
      {
         this.holder.addChild(_loc2_);
      }
   }
}

class ModelLoader
{
   
   private var holder:MovieClip;
   
   private var modelName:String;
   
   private var cb_fn:Function;
   
   private var itemId:String;
   
   public function ModelLoader(param1:String, param2:String, param3:String, param4:MovieClip, param5:Function = null)
   {
      super();
      this.holder = param4;
      this.modelName = param2;
      this.cb_fn = param5;
      this.itemId = param3;
      var _loc6_:MovieClip = new MovieClip();
      _loc6_ = Central.main.getLib("LoadingMc");
      param4.addChild(_loc6_);
      Central.main.dynamicLoad(param1,this.loadCallback);
   }
   
   private function loadCallback(param1:MovieClip) : void
   {
      GF.removeAllChild(this.holder);
      var _loc2_:MovieClip = GF.getAsset(param1,this.modelName);
      if(this.cb_fn != null)
      {
         this.cb_fn(param1,this.holder,this.itemId);
         return;
      }
      if(_loc2_)
      {
         this.holder.addChild(_loc2_);
      }
   }
}
