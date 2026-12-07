package Managers
{
   import Storage.AnimationLibrary;
   import Storage.Character;
   import Storage.Library;
   import Storage.PetInfo;
   import Storage.SkillLibrary;
   import br.com.stimuli.loading.BulkLoader;
   import br.com.stimuli.loading.BulkProgressEvent;
   import com.abrahamyan.liquid.ToolTip;
   import com.utils.GF;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.ErrorEvent;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   import id.ninjasage.EventHandler;
   
   public class NinjaSage
   {
      
      public static var obj:*;
      
      public static var loader:*;
      
      private static var eventHandler:*;
      
      private static var tooltip:*;
      
      private static var main:*;
      
      public static var loading:Boolean = false;
      
      private static var itemMaps:* = {};
      
      public function NinjaSage()
      {
         super();
      }
      
      public static function initTooltipAndEventHandler(param1:*) : void
      {
         main = param1;
         eventHandler = new EventHandler();
         tooltip = ToolTip.getInstance();
      }
      
      public static function generateRandomString(param1:Number) : String
      {
         var _loc2_:String = "abcdefghijklmopqrtuvwyzABCDEFGHIJKLMOPQRSTUVWYZ0123456789";
         var _loc3_:Number = _loc2_.length - 1;
         var _loc4_:String = "";
         var _loc5_:int = 0;
         while(_loc5_ < param1)
         {
            _loc4_ += _loc2_.charAt(Math.floor(Math.random() * _loc3_));
            _loc5_++;
         }
         return _loc4_;
      }
      
      public static function getMaterialAmount(param1:*) : *
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc2_:String = Character.character_materials;
         if(!_loc2_ || _loc2_ == "")
         {
            return 0;
         }
         var _loc3_:Array = _loc2_.indexOf(",") >= 0 ? _loc2_.split(",") : [_loc2_];
         for each(_loc4_ in _loc3_)
         {
            _loc5_ = _loc4_.split(":");
            if(_loc5_[0] == param1)
            {
               return _loc5_[1];
            }
         }
         return 0;
      }
      
      public static function clearLoader() : *
      {
         if(!loader)
         {
            return;
         }
         itemMaps = {};
         loader.clear();
         loader = null;
      }
      
      public static function loadIconSWF(param1:*, param2:* = null, param3:* = null, param4:* = null) : void
      {
         var swf:* = undefined;
         var path:* = param1;
         var name:* = param2;
         var mc:* = param3;
         var type:* = param4;
         var addItemToLoader:Function = function(param1:String, param2:String, param3:*, param4:*):void
         {
            var _loc5_:* = param2 + "-" + NinjaSage.generateRandomString(4);
            itemMaps[_loc5_] = {
               "id":_loc5_,
               "path":param1,
               "name":param2,
               "holder":param3,
               "type":param4
            };
            loader.add(param1 + "/" + param2 + ".swf",{"id":_loc5_});
         };
         var addOnceListener:Function = function(param1:BulkLoader, param2:String, param3:Function):void
         {
            if(!param1.hasEventListener(param2))
            {
               eventHandler.addListener(param1,param2,param3);
            }
         };
         loading = true;
         if(loader == null)
         {
            loader = BulkLoader.createUniqueNamedLoader(10,BulkLoader.LOG_INFO);
         }
         if(path is Array && name == null && mc == null)
         {
            for each(swf in path)
            {
               addItemToLoader(swf.path,swf.name,swf.holder,swf.type);
            }
         }
         else
         {
            addItemToLoader(path,name,mc,type);
         }
         if(!eventHandler)
         {
            eventHandler = new EventHandler();
         }
         addOnceListener(loader,BulkLoader.COMPLETE,onIconLoaded);
         addOnceListener(loader,BulkLoader.ERROR,onItemLoadError);
         addOnceListener(loader,BulkLoader.PROGRESS,onItemProgress);
         loader.start();
      }
      
      public static function onItemProgress(param1:BulkProgressEvent) : void
      {
         updateLoadedItems();
      }
      
      public static function onIconLoaded(param1:Event) : void
      {
         updateLoadedItems();
      }
      
      public static function onItemLoadError(param1:ErrorEvent) : void
      {
         param1.currentTarget.removeEventListener(param1.type,arguments.callee);
         param1.currentTarget.removeEventListener(BulkLoader.COMPLETE,onIconLoaded);
         loader.removeFailedItems();
      }
      
      private static function updateLoadedItems() : void
      {
         var _loc1_:* = undefined;
         for each(_loc1_ in itemMaps)
         {
            if(loader.hasItem(_loc1_.id,false))
            {
               addLoadedIconToHolder(loader.get(_loc1_.id),_loc1_);
            }
         }
      }
      
      private static function addLoadedIconToHolder(param1:*, param2:*) : void
      {
         var itemMC:MovieClip = null;
         var classMC:MovieClip = null;
         var type:* = undefined;
         var className:String = null;
         var bodyMC:* = undefined;
         var item:* = param1;
         var itemInfo:* = param2;
         var addToHolder:Function = function(param1:DisplayObject, param2:*):void
         {
            if(!Character.play_items_animation)
            {
               (param1 as MovieClip).stopAllMovieClips();
            }
            param2.addChild(param1);
         };
         if(itemInfo.type != null)
         {
            type = itemInfo.type;
            if(type == "with_holder")
            {
               itemMC = item.content.icon;
               addToHolder(itemMC,itemInfo.holder);
            }
            else if(type is Array)
            {
               for each(className in type)
               {
                  bodyMC = item.content[className];
                  addToHolder(bodyMC,itemInfo.holder[className]);
               }
            }
            else
            {
               if(type.indexOf("npc_") >= 0 || type.indexOf("ene_") >= 0 || type.indexOf("pet_") >= 0)
               {
                  classMC = item.content[type];
                  addStandByFrameScript(classMC);
               }
               else
               {
                  classMC = item.content[type];
               }
               addToHolder(classMC,itemInfo.holder);
            }
         }
         else
         {
            itemMC = item.content.icon;
            addToHolder(itemMC,itemInfo.holder.iconHolder || itemInfo.holder.icon.iconHolder || itemInfo.holder);
         }
         loading = false;
         loader.remove(itemInfo.id);
      }
      
      public static function loadItemIcon(param1:*, param2:*, param3:String = "") : void
      {
         var path:String;
         var holder:* = undefined;
         var holderForCurrency:* = undefined;
         var holderInfo:* = undefined;
         var getskillinfo:Object = null;
         var getpetinfo:Object = null;
         var getaniminfo:Object = null;
         var holderMC:* = param1;
         var rewardId:* = param2;
         var className:String = param3;
         var configureHolder:Function = function(param1:String, param2:Boolean):void
         {
            holder = holderMC[param1];
            holderForCurrency = holder.iconHolder;
            holderMC.rewardIcon.visible = !param2;
            holderMC.skillIcon.visible = param2;
            holderMC[param1].gotoAndStop(1);
            if(holderMC[param1].hasOwnProperty("colorType"))
            {
               holderMC[param1]["colorType"].gotoAndStop(1);
            }
            else
            {
               holderMC[param1].stopAllMovieClips();
            }
         };
         var loadRewardIcon:Function = function(param1:String, param2:*):void
         {
            var _loc3_:Class = getDefinitionByName(param1) as Class;
            var _loc4_:DisplayObject = holderForCurrency.getChildByName(param1);
            if(!_loc4_)
            {
               _loc4_ = new _loc3_();
               _loc4_.name = param1;
               if(_loc4_.hasOwnProperty("txt"))
               {
                  _loc4_["txt"].text = param2;
               }
               GF.removeAllChild(holderForCurrency);
               holderForCurrency.addChild(_loc4_);
            }
            else
            {
               _loc4_["txt"].text = param2;
            }
            setTooltip(param2);
         };
         var setTooltip:Function = function(param1:*):void
         {
            delete holderInfo.tooltipCache;
            holderInfo.tooltip = param1;
         };
         holder = holderMC;
         holderForCurrency = holderMC;
         holderInfo = holderMC.parent;
         var itemid:* = rewardId.split(":")[0];
         itemid = itemid.replace("%s",Character.character_gender);
         var itemType:* = itemid.split("_");
         var getiteminfo:* = Library.getItemInfo(itemid);
         if(className == "")
         {
            holderInfo = holderMC;
            configureHolder(itemType[0] == "skill" ? "skillIcon" : "rewardIcon",itemType[0] == "skill");
         }
         holderInfo.item_type = itemType[0];
         path = null;
         switch(itemType[0])
         {
            case "skill":
               path = "skills";
               getskillinfo = SkillLibrary.getSkillInfo(itemid);
               setTooltip(getskillinfo);
               break;
            case "pet":
               path = "pets";
               getpetinfo = PetInfo.getPetStats(itemid);
               setTooltip(getpetinfo);
               break;
            case "material":
               path = "materials";
               setTooltip(getiteminfo);
               break;
            case "essential":
               path = "essentials";
               setTooltip(getiteminfo);
               break;
            case "item":
               path = "consumables";
               setTooltip(getiteminfo);
               break;
            case "tokens":
            case "gold":
            case "tp":
            case "ss":
            case "prestige":
            case "merit":
            case "emblem":
            case "xp":
               loadRewardIcon(itemType[0],itemType[1]);
               break;
            case "ani":
               getaniminfo = AnimationLibrary.getAnimation(itemid);
               loadRewardIcon(itemid,getaniminfo);
               break;
            default:
               path = "items";
               setTooltip(getiteminfo);
         }
         if(path)
         {
            GF.removeAllChild(className ? holder : holder.iconHolder);
            loadIconSWF(path,itemid,holder,className || null);
         }
         if(!eventHandler)
         {
            eventHandler = new EventHandler();
         }
         if(!holderInfo.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            eventHandler.addListener(holderInfo,MouseEvent.MOUSE_OVER,toolTiponOver);
         }
         if(!holderInfo.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            eventHandler.addListener(holderInfo,MouseEvent.MOUSE_OUT,toolTiponOut);
         }
      }
      
      public static function toolTiponOver(param1:MouseEvent) : void
      {
         var formatDesc:Function;
         var tooltipData:Object = null;
         var desc:String = null;
         var itemType:String = null;
         var e:MouseEvent = param1;
         var mc:MovieClip = e.currentTarget as MovieClip;
         if(!mc)
         {
            return;
         }
         if(!mc.tooltipCache)
         {
            formatDesc = function(param1:String, param2:String, param3:String, param4:String = "", param5:String = ""):String
            {
               var _loc6_:String = "";
               switch(param2)
               {
                  case "Material":
                     _loc6_ = "\n<font color=\"#00cc00\">Owned: " + Character.getMaterialAmount(tooltipData.item_id) + "</font>";
                     break;
                  case "Essential":
                     _loc6_ = "\n<font color=\"#00cc00\">Owned: " + Character.getEssentialAmount(tooltipData.item_id) + "</font>";
                     break;
                  case "Item":
                     _loc6_ = "\n<font color=\"#00cc00\">Owned: " + Character.getConsumableAmount(tooltipData.item_id) + "</font>";
               }
               return param1 + "\n(" + param2 + ")\n\nLevel " + param3 + param4 + _loc6_ + "\n\n" + param5;
            };
            tooltipData = mc.tooltip;
            itemType = mc.item_type;
            switch(itemType)
            {
               case "skill":
                  desc = formatDesc(tooltipData.skill_name,"Skill",tooltipData.skill_level,"\n<font color=\"#ff0000\">Damage: " + tooltipData.skill_damage + "</font>\n<font color=\"#0000ff\">CP Cost: " + tooltipData.skill_cp_cost + "</font>\n<font color=\"#ffcc00\">Cooldown: " + tooltipData.skill_cooldown + "</font>",tooltipData.skill_description);
                  break;
               case "wpn":
                  desc = formatDesc(tooltipData.item_name,"Weapon",tooltipData.item_level,"\n<font color=\"#ff0000\">Damage: " + tooltipData.item_damage + "</font>",tooltipData.item_description);
                  break;
               case "back":
               case "set":
               case "hair":
               case "accessory":
               case "material":
               case "item":
               case "essential":
                  desc = formatDesc(tooltipData.item_name,capitalizeFirstLetter(itemType),tooltipData.item_level,"",tooltipData.item_description);
                  break;
               case "pet":
                  desc = tooltipData.pet_name + "\n(Pet)\n\n" + tooltipData.description;
                  break;
               case "tokens":
                  desc = "(Token)\n" + tooltipData + " Tokens";
                  break;
               case "gold":
                  desc = "(Gold)\n" + tooltipData + " Gold";
                  break;
               case "tp":
                  desc = "(TP)\n" + tooltipData + " TP";
                  break;
               case "xp":
                  desc = "(XP)\n" + tooltipData + " XP";
                  break;
               case "ss":
                  desc = "(SS)\n" + tooltipData + " SS";
                  break;
               case "prestige":
                  desc = "(Prestige)\n" + tooltipData + " Prestige";
                  break;
               case "merit":
                  desc = "(Merit)\n" + tooltipData + " Merit";
                  break;
               case "emblem":
                  desc = "(Emblem)\nEmblem";
                  break;
               case "ani":
                  desc = "(" + capitalizeFirstLetter(tooltipData.category) + " Animation)\n" + tooltipData.name;
                  break;
               default:
                  desc = "";
            }
            mc.tooltipCache = desc;
         }
         main.stage.addChild(tooltip);
         tooltip.followMouse = true;
         tooltip.fixedWidth = 350;
         tooltip.multiLine = true;
         tooltip.show(mc.tooltipCache);
      }
      
      public static function capitalizeFirstLetter(param1:String) : String
      {
         return param1.charAt(0).toUpperCase() + param1.slice(1);
      }
      
      public static function toolTiponOut(param1:MouseEvent) : void
      {
         tooltip.hide();
      }
      
      public static function showDynamicTooltip(param1:*, param2:String) : void
      {
         param1.metaData = {"tooltip_text":param2};
         if(!eventHandler)
         {
            eventHandler = new EventHandler();
         }
         eventHandler.addListener(param1,MouseEvent.ROLL_OVER,showTextDynamicTooltip);
         eventHandler.addListener(param1,MouseEvent.ROLL_OUT,toolTiponOut);
      }
      
      public static function showTextDynamicTooltip(param1:Event) : void
      {
         main.stage.addChild(tooltip);
         tooltip.followMouse = true;
         tooltip.fixedWidth = 300;
         tooltip.multiLine = true;
         tooltip.show(param1.currentTarget.metaData.tooltip_text);
      }
      
      public static function clearDynamicTooltip(param1:*) : *
      {
         param1.metaData = {};
         if(!eventHandler)
         {
            eventHandler = new EventHandler();
         }
         eventHandler.removeListener(param1,MouseEvent.ROLL_OVER,showTextDynamicTooltip);
         eventHandler.removeListener(param1,MouseEvent.ROLL_OUT,toolTiponOut);
      }
      
      public static function clearEventListener() : void
      {
         if(eventHandler)
         {
            eventHandler.removeAllEventListeners();
         }
      }
      
      public static function addStandByFrameScript(param1:*, param2:String = "standby") : *
      {
         var mc:* = param1;
         var labelName:String = param2;
         var labelFrame:Object = getLabelFrames(mc,labelName);
         mc.addFrameScript(labelFrame.end - 1,function():void
         {
            mc.gotoAndPlay(labelName);
         });
      }
      
      public static function getLabelFrames(param1:MovieClip, param2:String) : Object
      {
         var _loc6_:* = undefined;
         var _loc3_:int = -1;
         var _loc4_:int = -1;
         var _loc5_:int = 0;
         while(_loc5_ < param1.currentLabels.length)
         {
            _loc6_ = param1.currentLabels[_loc5_];
            if(_loc6_.name == param2)
            {
               _loc3_ = int(_loc6_.frame);
               if(_loc5_ + 1 < param1.currentLabels.length)
               {
                  _loc4_ = param1.currentLabels[_loc5_ + 1].frame - 1;
               }
               else
               {
                  _loc4_ = param1.totalFrames;
               }
               break;
            }
            _loc5_++;
         }
         return {
            "start":_loc3_,
            "end":_loc4_
         };
      }
   }
}

