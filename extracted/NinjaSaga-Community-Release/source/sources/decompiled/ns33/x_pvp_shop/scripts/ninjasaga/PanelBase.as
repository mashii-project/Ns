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
         var GetMc:Function;
         var dimFilter:ColorMatrixFilter;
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
         GetMc = function(mainMc:*, link:Array):*
         {
            for(var i:int = 0; i < link.length; i++)
            {
               if(!mainMc[link[i]])
               {
                  return null;
               }
               mainMc = mainMc[link[i]];
            }
            return mainMc;
         };
         dimFilter = CreateFilter.getSaturationFilter(0);
         tmpArr = this.panelContent.arrA;
         for(i = 0; i < tmpArr.length; i += 2)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.htmlText = txt;
            }
         }
         tmpArr = this.panelContent.arrB;
         for(i = 0; i < tmpArr.length; i += 4)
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
         }
         tmpArr = this.panelContent.arrC;
         for(i = 0; i < tmpArr.length; i += 3)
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
         }
         tmpArr = this.panelContent.arrD;
         for(i = 0; i < tmpArr.length; i += 2)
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
         }
         tmpArr = this.panelContent.arrE;
         for(i = 0; i < tmpArr.length; i += 2)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               mc.visible = tmpArr[i + 1];
            }
         }
         tmpArr = this.panelContent.arrF;
         for(i = 0; i < tmpArr.length; i += 2)
         {
            mc = GetMc(this.mc,tmpArr[i]);
            if(mc)
            {
               txt = tmpArr[i + 1];
               mc.stop();
               Central.main.hideDynamicTooltip(mc);
               Central.main.showDynamicTooltip(mc,txt);
            }
         }
         tmpArr = this.panelContent.arrG;
         for(i = 0; i < tmpArr.length; i += 4)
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
         }
         if(Central.main.mapMenu)
         {
            Central.main.updateMenu();
         }
      }
      
      public function destroyPanelContent(linkArr:Array) : void
      {
         var GetMc:Function = function(mainMc:*, link:Array):*
         {
            for(var i:int = 0; i < link.length; i++)
            {
               if(!mainMc[link[i]])
               {
                  return null;
               }
               mainMc = mainMc[link[i]];
            }
            return mainMc;
         };
         var mc:* = GetMc(this.mc,linkArr);
         if(mc)
         {
            mc.itemId = undefined;
         }
      }
   }
}

