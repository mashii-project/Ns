package ninjasaga.linkage.panel
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.text.TextField;
   import ninjasaga.Central;
   import ninjasaga.data.TitleData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol88")]
   public class Achievement extends MovieClip
   {
      
      public var apTitleTxt:TextField;
      
      public var pageMc:MovieClip;
      
      public var recentBtn:MovieClip;
      
      public var missionBtn:MovieClip;
      
      public var huntingBtn:MovieClip;
      
      public var apTxt:TextField;
      
      public var item_1:MovieClip;
      
      public var item_2:MovieClip;
      
      public var item_3:MovieClip;
      
      public var skillBtn:MovieClip;
      
      public var specialBtn:MovieClip;
      
      public var achievementIcon:MovieClip;
      
      public var titleTxt:TextField;
      
      public var closeBtn:SimpleButton;
      
      public var pvpBtn:MovieClip;
      
      public var recentMc:MovieClip;
      
      public var battleBtn:MovieClip;
      
      public var characterBtn:MovieClip;
      
      private var mainChar:*;
      
      private var selectedCategory:int = 0;
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var saturationFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private const TAB_BUTTON:Array = ["recentBtn","battleBtn","characterBtn","missionBtn","skillBtn"];
      
      public function Achievement()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6);
      }
      
      public function show(name:String = null, charObj:Object = null) : void
      {
         if(name != null)
         {
            this.mainChar = charObj;
         }
         else
         {
            this.mainChar = Central.main.getMainChar();
         }
         this.gotoAndPlay("show");
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         this.gotoAndStop("idle");
         Central.main.removeOverlayPanel();
      }
      
      public function onShow() : void
      {
         var i:int = 0;
         var headSwf:MovieClip = null;
         this.stop();
         if(this.mainChar == Central.main.getMainChar())
         {
            this["titleTxt"].text = Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT);
         }
         else
         {
            headSwf = new MovieClip();
            headSwf = this.mainChar.getHead();
            headSwf.scaleX *= 1.5;
            headSwf.scaleY *= 1.5;
            this["headIcon"].addChild(headSwf);
            this["titleTxt"].text = this.mainChar.getCharacterName() + " " + Central.main.langLib.get(1592) + " " + Central.main.langLib.titleTxt(TitleData.ACHIEVEMENT);
         }
         this["closeBtn"].addEventListener(MouseEvent.CLICK,this.hide);
         Central.main.showDynamicTooltip(this["achievementIcon"],String("<font size=\'16\'>" + Central.main.langLib.get(1446) + "</font>"),true);
         var btnArr:Array = this.TAB_BUTTON;
         for(i = 0; i < btnArr.length; i++)
         {
            this[btnArr[i]]["clickMask"].buttonMode = true;
            this[btnArr[i]].addEventListener(MouseEvent.CLICK,this.selectCategory);
            this[btnArr[i]].gotoAndStop("unselect");
         }
         this["pvpBtn"].visible = false;
         this["huntingBtn"].visible = false;
         this["specialBtn"].visible = false;
         this["pageMc"]["nextPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["pageMc"]["prevPageBtn"].addEventListener(MouseEvent.CLICK,this.changePage);
         this["apTitleTxt"].htmlText = "";
         this["apTxt"].htmlText = String(this.mainChar.achievementPoint);
         this["recentBtn"].gotoAndStop("select");
         this.refreshPage();
      }
      
      private function selectCategory(evt:MouseEvent) : void
      {
         var changeCategory:int = this.TAB_BUTTON.indexOf(evt.currentTarget.name);
         if(changeCategory < 0)
         {
            return;
         }
         if(this.selectedCategory == changeCategory)
         {
            return;
         }
         this[this.TAB_BUTTON[this.selectedCategory]].gotoAndStop("unselect");
         this.selectedCategory = changeCategory;
         this[this.TAB_BUTTON[this.selectedCategory]].gotoAndStop("select");
         this.curPage = 1;
         this.refreshPage();
      }
      
      private function refreshPage() : void
      {
         var i:uint = 0;
         var k:uint = 0;
         var btnSeq:int = 0;
         var finalItemNumber:int = 0;
         var achData:Object = null;
         var mc:MovieClip = null;
         var achArr:Array = null;
         var catGroup:Array = null;
         var itemMc:MovieClip = null;
         var progressObj:Object = null;
         var typeName:String = null;
         var iconHolder:MovieClip = null;
         var icon:MovieClip = null;
         var iconPath:String = null;
         var selectedArr:Array = [];
         var itemPerPage:int = 3;
         var iconPerItem:int = 7;
         var groupedAch:HashMap = new HashMap();
         for(i = 1; i <= itemPerPage; i++)
         {
            this["item_" + i].visible = false;
            this["item_" + i]["titleTxt"].htmlText = "";
            this["item_" + i]["descTxt"].htmlText = "";
            for(k = 1; k <= iconPerItem; k++)
            {
               mc = this["item_" + i]["item_" + k];
               GF.removeAllChild(mc["iconHolder"]);
               mc.gotoAndStop("idle");
               mc["progressTxt"].text = "";
               Central.main.hideDynamicTooltip(mc);
               mc["percentBar"].scaleX = 0;
               mc.visible = false;
            }
         }
         if(this.selectedCategory == 0)
         {
            this["recentMc"].gotoAndPlay("show");
            this["pageMc"].visible = false;
            return;
         }
         this["recentMc"].gotoAndStop("idle");
         this["pageMc"].visible = true;
         achArr = Central.main.ACHIEVEMENT_DATA.toArray();
         for(i = 0; i < achArr.length; i++)
         {
            if(this.selectedCategory == 0)
            {
               selectedArr.push(Central.main.ACHIEVEMENT_DATA.find(achArr[i]));
            }
            else if(achArr[i].category == this.selectedCategory)
            {
               if(achArr[i].hidden == 1)
               {
                  if(this.mainChar.achievement.indexOf(achArr[i].id) >= 0)
                  {
                     selectedArr.push(achArr[i]);
                  }
               }
               else
               {
                  selectedArr.push(achArr[i]);
               }
            }
         }
         for(i = 0; i < selectedArr.length; i++)
         {
            achData = selectedArr[i];
            if(achData)
            {
               if(groupedAch.containsKey(achData.type))
               {
                  catGroup = groupedAch.find(achData.type);
               }
               else
               {
                  catGroup = [];
               }
               catGroup.push(achData);
               groupedAch.insert(achData.type,catGroup);
            }
         }
         selectedArr = groupedAch.getKeySet();
         this.totalPage = Math.ceil(selectedArr.length / itemPerPage);
         finalItemNumber = this.curPage * itemPerPage;
         if(selectedArr.length < finalItemNumber)
         {
            finalItemNumber = int(selectedArr.length);
         }
         for(i = (this.curPage - 1) * itemPerPage; i < finalItemNumber; i++)
         {
            btnSeq++;
            catGroup = groupedAch.find(selectedArr[i]);
            itemMc = this["item_" + btnSeq];
            itemMc.visible = true;
            progressObj = null;
            if(Central.main.achievementData.ALL_BATTLE_STAT.indexOf(selectedArr[i]) >= 0)
            {
               typeName = Central.main.achievementData.getAchievementTypeData(selectedArr[i]);
               progressObj = Central.main.achievement.getProgress(selectedArr[i],this.mainChar.statisticBattle[typeName],this.mainChar);
            }
            if(Central.main.achievementData.ALL_CHAR_STAT.indexOf(selectedArr[i]) >= 0)
            {
               typeName = Central.main.achievementData.getAchievementTypeData(selectedArr[i]);
               progressObj = Central.main.achievement.getProgress(selectedArr[i],this.mainChar.statisticChar[typeName],this.mainChar);
            }
            for(k = 0; k < catGroup.length; k++)
            {
               achData = catGroup[k];
               if(achData)
               {
                  if(k == 0 || this.mainChar.achievement.indexOf(achData.id) >= 0)
                  {
                     itemMc["titleTxt"].htmlText = achData.name;
                     itemMc["descTxt"].htmlText = achData.description;
                  }
                  iconHolder = itemMc["item_" + (k + 1)];
                  icon = Central.main.getLib("LoadingMc");
                  iconPath = "ach_" + achData.id;
                  Central.main.proc.loadIcon(iconPath,icon,iconPath,null);
                  iconHolder["iconHolder"].addChild(icon);
                  Central.main.showDynamicTooltip(iconHolder,String("<font size=\'16\'>" + achData.description + "</font>"),true);
                  iconHolder.gotoAndStop("idle");
                  iconHolder["progressTxt"].text = "";
                  if(progressObj)
                  {
                     if(this.mainChar.achievement.indexOf(achData.id) < 0 && achData.id == progressObj.achievementId)
                     {
                        iconHolder.gotoAndStop("show");
                        iconHolder["progressTxt"].text = String(Central.main.langLib.get(1436)).replace("[valprogress]",progressObj.progressValue);
                        iconHolder["percentBar"].scaleX = (achData.requirement - progressObj.progressValue) / achData.requirement;
                     }
                  }
                  if(this.mainChar.achievement.indexOf(achData.id) >= 0)
                  {
                     iconHolder["iconHolder"].filters = [];
                  }
                  else
                  {
                     iconHolder["iconHolder"].filters = [this.saturationFilter];
                  }
                  iconHolder.visible = true;
               }
            }
         }
         this["pageMc"]["pageTxt"].htmlText = this.curPage + " / " + this.totalPage;
      }
      
      private function changePage(evt:MouseEvent) : void
      {
         switch(evt.currentTarget.name)
         {
            case "prevPageBtn":
               if(this.curPage <= 1)
               {
                  return;
               }
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
               }
               break;
            case "nextPageBtn":
               if(this.curPage >= this.totalPage)
               {
                  return;
               }
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
               }
         }
         this.refreshPage();
      }
      
      public function onRecent(mc:MovieClip) : void
      {
         var achArr:Array = null;
         var i:int = 0;
         var achMc:MovieClip = null;
         var achData:Object = null;
         var tooltipStr:String = null;
         var icon:MovieClip = null;
         var iconPath:String = null;
         mc.stop();
         var selectedArr:Array = [];
         var numOfRecent:int = 8;
         mc["titleTxt"].text = Central.main.langLib.get(1445);
         for(i = 1; i <= numOfRecent; i++)
         {
            achMc = mc["ach_" + i];
            GF.removeAllChild(achMc["iconHolder"]);
            achMc["titleTxt"].text = "";
            achMc["descTxt"].text = "";
         }
         achArr = this.mainChar.recentAchievement;
         for(i = 0; i < achArr.length; i++)
         {
            selectedArr.push(Central.main.ACHIEVEMENT_DATA.find(achArr[i]));
         }
         for(i = 0; i < selectedArr.length; i++)
         {
            achData = selectedArr[i];
            if(achData)
            {
               achMc = mc["ach_" + (i + 1)];
               achMc["titleTxt"].htmlText = achData.name;
               achMc["descTxt"].htmlText = achData.description;
               tooltipStr = "<b>" + achData.name + "</b><br><br>" + achData.description;
               Central.main.showDynamicTooltip(achMc,String("<font size=\'16\'>" + tooltipStr + "</font>"),true);
               icon = Central.main.getLib("LoadingMc");
               iconPath = "ach_" + achData.id;
               Central.main.proc.loadIcon(iconPath,icon,iconPath,null);
               achMc["iconHolder"].addChild(icon);
            }
         }
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame6() : *
      {
         this.onShow();
      }
   }
}

