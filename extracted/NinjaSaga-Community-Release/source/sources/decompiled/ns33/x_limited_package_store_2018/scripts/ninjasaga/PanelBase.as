package ninjasaga
{
   import com.utils.CreateFilter;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.data.AppData;
   
   public class PanelBase extends MovieClip
   {
      
      protected var mc:*;
      
      protected var panelContent:Object = {};
      
      protected var isZh:Boolean = AppData.lang == AppData.ZH;
      
      protected var isEn:Boolean = AppData.lang == AppData.EN;
      
      public function PanelBase()
      {
         super();
      }
      
      protected function setPanelContent() : void
      {
      }
      
      public function loadPanelContent() : void
      {
         var GetMc:Function = null;
         var dimFilter:ColorMatrixFilter = null;
         var i:int = 0;
         var txt:String = null;
         var func:Function = null;
         var mc:* = undefined;
         var tmpArr:Array = null;
         var itemId:String = null;
         var amount:String = null;
         var isNew:Boolean = false;
         this.panelContent.arrA = [];
         this.panelContent.arrB = [];
         this.panelContent.arrC = [];
         this.panelContent.arrD = [];
         this.panelContent.arrE = [];
         this.panelContent.arrF = [];
         this.panelContent.arrG = [];
         this.setPanelContent();
         GetMc = function(param1:*, param2:Array):*
         {
            var _loc3_:int = 0;
            while(_loc3_ < param2.length)
            {
               if(!param1[param2[_loc3_]])
               {
                  return null;
               }
               param1 = param1[param2[_loc3_]];
               _loc3_++;
            }
            return param1;
         };
         dimFilter = CreateFilter.getSaturationFilter(0);
         tmpArr = this.panelContent.arrA;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.htmlText = txt;
            }
            i += 2;
         }
         tmpArr = this.panelContent.arrB;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               func = tmpArr[i + 1];
               txt = tmpArr[i + 2];
               Central.main.disableButton(mc,func,txt);
               mc.filters = [dimFilter];
               mc.buttonMode = false;
               if(tmpArr[i + 3])
               {
                  Central.main.initButton(mc,func,txt);
                  mc.filters = null;
                  mc.buttonMode = true;
               }
            }
            i += 4;
         }
         tmpArr = this.panelContent.arrC;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               func = tmpArr[i + 1];
               mc.removeEventListener(MouseEvent.CLICK,func);
               if(mc is MovieClip)
               {
                  mc.buttonMode = false;
               }
               if(tmpArr[i + 2])
               {
                  mc.addEventListener(MouseEvent.CLICK,func);
                  if(mc is MovieClip)
                  {
                     mc.buttonMode = true;
                  }
               }
            }
            i += 3;
         }
         tmpArr = this.panelContent.arrD;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               if(tmpArr[i + 1])
               {
                  mc.filters = null;
               }
               else
               {
                  mc.filters = [dimFilter];
               }
            }
            i += 2;
         }
         tmpArr = this.panelContent.arrE;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               mc.visible = tmpArr[i + 1];
            }
            i += 2;
         }
         tmpArr = this.panelContent.arrF;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.stop();
               Central.main.hideDynamicTooltip(mc);
               Central.main.showDynamicTooltip(mc,txt);
            }
            i += 2;
         }
         tmpArr = this.panelContent.arrG;
         i = 0;
         while(i < tmpArr.length)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            itemId = tmpArr[i + 1];
            amount = tmpArr[i + 2];
            isNew = Boolean(tmpArr[i + 3]);
            txt = itemId + ":" + amount;
            if(Boolean(mc) && mc.itemId != txt)
            {
               mc.itemId = txt;
               Central.main.showIconData(mc,itemId,amount,isNew);
            }
            i += 4;
         }
         if(Central.main.mapMenu)
         {
            Central.main.updateMenu();
         }
      }
      
      public function destroyPanelContent(param1:Array) : void
      {
         var linkArr:Array = param1;
         var GetMc:Function = function(param1:*, param2:Array):*
         {
            var _loc3_:int = 0;
            while(_loc3_ < param2.length)
            {
               if(!param1[param2[_loc3_]])
               {
                  return null;
               }
               param1 = param1[param2[_loc3_]];
               _loc3_++;
            }
            return param1;
         };
         var mc:* = GetMc(this.mc,linkArr);
         if(mc)
         {
            mc.itemId = undefined;
         }
      }
   }
}

