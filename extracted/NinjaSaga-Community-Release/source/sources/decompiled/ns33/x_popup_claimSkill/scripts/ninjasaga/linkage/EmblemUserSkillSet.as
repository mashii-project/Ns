package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.Out;
   import de.polygonal.ds.HashMap;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Data;
   import ninjasaga.data.InventoryData;
   import ninjasaga.data.SkillData;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TitleData;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol134")]
   public class EmblemUserSkillSet extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array = [];
      
      private var tokenNum:int = 10;
      
      private var SKILL_PER_PAGE:int = 15;
      
      private var totalPage:int = 1;
      
      private var curPage:int = 1;
      
      private var count:int = 0;
      
      private var selectedSkillArr:Array = [];
      
      private var selectedSkillClaimArr:Array = [];
      
      private var selectedSkillType:String = "";
      
      private const ICON_SCALE:Number = 1;
      
      private const SKILL_TYPE_ARR:Array = ["wind","fire","lightning","earth","water"];
      
      private const WIND_SKILL:Array = ["skill13","skill16","skill6","skill17","skill29","skill30","skill45","skill46","skill52","skill39","skill69","skill67","skill74","skill82","skill85","skill92","skill97","skill140","skill102","skill161","skill146","skill123","skill112","skill118","skill151","skill156","skill203","skill171","skill285","skill126","skill166","skill178","skill287","skill215","skill319","skill314","skill329","skill324","skill625"];
      
      private const FIRE_SKILL:Array = ["skill10","skill20","skill28","skill11","skill19","skill18","skill21","skill47","skill53","skill36","skill70","skill65","skill75","skill79","skill86","skill93","skill98","skill141","skill103","skill162","skill147","skill130","skill113","skill117","skill152","skill157","skill204","skill172","skill234","skill127","skill167","skill179","skill236","skill216","skill320","skill315","skill325","skill330","skill629"];
      
      private const LIGHTING_SKILL:Array = ["skill1","skill38","skill14","skill26","skill5","skill15","skill27","skill49","skill54","skill35","skill71","skill66","skill76","skill83","skill87","skill94","skill100","skill142","skill104","skill163","skill148","skill135","skill114","skill119","skill153","skill158","skill205","skill173","skill302","skill125","skill168","skill180","skill304","skill316","skill217","skill321","skill331","skill326","skill633"];
      
      private const EARTH_SKILL:Array = ["skill12","skill34","skill7","skill31","skill32","skill44","skill48","skill50","skill55","skill59","skill72","skill63","skill77","skill80","skill88","skill95","skill99","skill143","skill105","skill164","skill149","skill120","skill115","skill132","skill154","skill159","skill206","skill174","skill251","skill128","skill169","skill181","skill253","skill218","skill322","skill327","skill317","skill332","skill637"];
      
      private const WATER_SKILL:Array = ["skill9","skill24","skill22","skill33","skill23","skill58","skill25","skill40","skill51","skill56","skill60","skill73","skill64","skill78","skill84","skill81","skill89","skill96","skill110","skill101","skill144","skill111","skill106","skill165","skill150","skill196","skill133","skill116","skill197","skill121","skill155","skill160","skill207","skill198","skill175","skill268","skill129","skill199","skill170","skill182","skill200","skill270","skill323","skill318","skill219","skill371","skill328","skill333","skill372","skill641"];
      
      public function EmblemUserSkillSet()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,9,this.frame10,16,this.frame17,29,this.frame30);
         this.langArr = Central.main.langLib.get(1634);
      }
      
      public function show() : void
      {
         Out.debug(this,"show ");
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         try
         {
            if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
            {
               Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"Close_SkillSet");
            }
         }
         catch(err:Error)
         {
            Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
         }
         Out.debug(this,"hide");
         if(Central.main.isPopupType == "gear")
         {
            Central.main.mapMenu.updateEquipmentListEssence();
         }
         this.gotoAndPlay(Timeline.EXIT);
         Central.main.removeEventPopupPanel();
      }
      
      public function onExit() : void
      {
         Out.debug(this,"onExit");
      }
      
      public function onShow(mc:MovieClip) : void
      {
         mc = mc["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         mc["titleTxt"].text = this.langArr[14];
         mc["subTitleTxt"].text = this.langArr[15];
         mc["warningTxt"].text = this.langArr[19];
         mc["titleTxt2"].text = this.langArr[29];
         this.updatePanel();
      }
      
      private function updatePanel() : void
      {
         var i:* = undefined;
         var j:uint = 0;
         var skillType:String = null;
         var obj:Object = null;
         Out.debug(this,"updatePanel");
         var mc:MovieClip = this["panel"];
         var skillDataTemp:Array = [];
         var skillData:Array = [];
         var seq:int = 0;
         var skillTypes:HashMap = Central.main.getMainChar().getSkillTypes(true);
         var arr:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         Out.debug(this,"updatePanel :: length >> " + arr.length);
         this.count = 0;
         for(i = 0; i < arr.length; i++)
         {
            Out.debug(this,"updatePanel :: arr[i]  >>" + arr[i]);
            if(arr[i] == "item503")
            {
               ++this.count;
            }
         }
         mc["essenceNum"].text = this.count;
         if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
         {
            if(Central.main.premium_claim_skill_set)
            {
               mc["claimBtn"].visible = true;
               Central.main.initButton(mc["claimBtn"],this.gotoClaimSkillItem,ButtonData.CLAIM);
               mc["claimBtn"].filters = null;
            }
            else
            {
               mc["claimBtn"].visible = true;
               Central.main.disableButton(mc["claimBtn"],this.gotoClaimSkillItem,this.langArr[40]);
               mc["claimBtn"].filters = [this.dimFilter];
            }
         }
         else
         {
            mc["claimBtn"].visible = false;
         }
         if(Central.main.isTrailEmblem)
         {
            mc["claimBtn"].visible = false;
         }
         seq = 1;
         for(i = 0; i < this.SKILL_TYPE_ARR.length; i++)
         {
            skillType = this.SKILL_TYPE_ARR[i];
            if(Central.main.getMainChar().hasSkillType(skillType))
            {
               switch(skillType)
               {
                  case "wind":
                     skillDataTemp = this.WIND_SKILL;
                     break;
                  case "fire":
                     skillDataTemp = this.FIRE_SKILL;
                     break;
                  case "lightning":
                     skillDataTemp = this.LIGHTING_SKILL;
                     break;
                  case "earth":
                     skillDataTemp = this.EARTH_SKILL;
                     break;
                  case "water":
                     skillDataTemp = this.WATER_SKILL;
               }
               mc["tab" + seq].hasSkillType = 0;
               for(j = 0; j < skillDataTemp.length; j++)
               {
                  obj = null;
                  if(Central.main.SKILL_DATA[skillDataTemp[j]])
                  {
                     obj = Central.main.SKILL_DATA[skillDataTemp[j]];
                  }
                  if(obj)
                  {
                     if(obj.upgrade_group > 0)
                     {
                        if(!this.hasUpgradedSkill(obj.upgrade_group))
                        {
                           mc["tab" + seq].hasSkillType = 1;
                           break;
                        }
                     }
                     else if(!Central.main.getMainChar().hasSkill(obj.id))
                     {
                        mc["tab" + seq].hasSkillType = 1;
                        break;
                     }
                  }
               }
            }
            else if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
            {
               if(int(skillTypes.toArray().length) < 3)
               {
                  mc["tab" + seq].hasSkillType = 1;
               }
               else
               {
                  mc["tab" + seq].hasSkillType = 2;
               }
            }
            else if(int(skillTypes.toArray().length) < 2)
            {
               mc["tab" + seq].hasSkillType = 1;
            }
            else
            {
               mc["tab" + seq].hasSkillType = 2;
            }
            seq++;
         }
         for(i = 1; i < 6; i++)
         {
            mc["tab" + i]["skillIcon"].gotoAndStop(i);
            mc["tab" + i]["btnHelp"].addEventListener(MouseEvent.CLICK,this.showHelp);
            if(mc["tab" + i].hasSkillType == 1)
            {
               mc["tab" + i]["lockTxt"].text = "";
               mc["tab" + i]["learnedTxt"].text = "";
               mc["tab" + i]["tickIcon"].visible = false;
               if(Central.main.account.getAccountType() == Central.main.account.PREMIUM)
               {
                  mc["tab" + i]["claimBtn"].visible = true;
                  mc["tab" + i]["IconMc"].visible = true;
                  mc["tab" + i]["NumMc"].visible = true;
                  mc["tab" + i]["upgradeBtn"].visible = false;
                  Central.main.disableButton(mc["tab" + i]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
                  if(this.count > 0)
                  {
                     Central.main.initButton(mc["tab" + i]["claimBtn"],this.gotoClaimSkill,ButtonData.LEARN);
                     mc["tab" + i]["claimBtn"].filters = null;
                  }
                  else
                  {
                     Central.main.disableButton(mc["tab" + i]["claimBtn"],this.gotoClaimSkill,ButtonData.LEARN);
                     mc["tab" + i]["claimBtn"].filters = [this.dimFilter];
                  }
               }
               else if(this.count > 0)
               {
                  Central.main.initButton(mc["tab" + i]["claimBtn"],this.gotoClaimSkill,ButtonData.LEARN);
                  mc["tab" + i]["claimBtn"].filters = null;
                  mc["tab" + i]["claimBtn"].visible = true;
                  mc["tab" + i]["IconMc"].visible = true;
                  mc["tab" + i]["NumMc"].visible = true;
                  mc["tab" + i]["upgradeBtn"].visible = false;
                  Central.main.disableButton(mc["tab" + i]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
               }
               else
               {
                  mc["tab" + i]["claimBtn"].visible = false;
                  mc["tab" + i]["IconMc"].visible = false;
                  mc["tab" + i]["NumMc"].visible = false;
                  mc["tab" + i]["upgradeBtn"].visible = true;
                  Central.main.disableButton(mc["tab" + i]["claimBtn"],this.gotoClaimSkill,ButtonData.LEARN);
                  Central.main.initButton(mc["tab" + i]["upgradeBtn"],this.showUpgradePage,ButtonData.GETNOW);
               }
            }
            else if(mc["tab" + i].hasSkillType == 0)
            {
               mc["tab" + i]["lockTxt"].text = "";
               mc["tab" + i]["learnedTxt"].text = this.langArr[17];
               mc["tab" + i]["tickIcon"].visible = true;
               mc["tab" + i]["claimBtn"].visible = false;
               mc["tab" + i]["IconMc"].visible = false;
               mc["tab" + i]["NumMc"].visible = false;
               mc["tab" + i]["upgradeBtn"].visible = false;
            }
            else if(mc["tab" + i].hasSkillType == 2)
            {
               mc["tab" + i]["lockTxt"].text = this.langArr[16];
               mc["tab" + i]["learnedTxt"].text = "";
               mc["tab" + i]["tickIcon"].visible = false;
               mc["tab" + i]["claimBtn"].visible = false;
               mc["tab" + i]["IconMc"].visible = false;
               mc["tab" + i]["NumMc"].visible = false;
               mc["tab" + i]["upgradeBtn"].visible = false;
            }
         }
      }
      
      private function gotoClaimSkillItem(evt:MouseEvent) : void
      {
         var tempEssenceArr:Array = Central.main.getMainChar().getInventory(InventoryData.TYPE_ESSENCE);
         if(tempEssenceArr.length >= Data.INV_SPACE_ESSENCE)
         {
            tempEssenceArr = [];
            Central.main.showInfo(String(Central.main.langLib.get(1575)[16]).replace("[valtype]",Central.main.langLib.titleTxt(TitleData.NINJA_ESSENCE)));
            return;
         }
         var mc:MovieClip = this["panel"]["popupConfirmMc"];
         mc.gotoAndPlay("show");
      }
      
      public function onConfirmClaimGift(mc:MovieClip) : void
      {
         mc["panel"]["noticeTxt"].text = this.langArr[11];
         Central.main.initButton(mc["panel"]["okMc"],this.confirmClaimSkillItem,ButtonData.ACCEPT);
         Central.main.initButton(mc["panel"]["btnClose"],this.hideConfirmClaimGift,ButtonData.BACK);
      }
      
      private function hideConfirmClaimGift(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["panel"]["popupConfirmMc"];
         mc.gotoAndPlay("exit");
      }
      
      private function confirmClaimSkillItem(evt:MouseEvent) : void
      {
         this.hideConfirmClaimGift();
         Central.main.showAmfLoading();
         if(Central.main.premium_claim_skill_set)
         {
            Central.main.amfClient.service("SpecialReward.premiumClaimSkillSet",[Central.main.account.getAccountSessionKey()],this.claimSkillItemResponse);
         }
      }
      
      private function claimSkillItemResponse(response:Object) : void
      {
         var mc:MovieClip = null;
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.premium_claim_skill_set = false;
            mc = this["panel"]["popUpGetReward"];
            mc.gotoAndPlay("show");
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EMBLEM_DAILY,Central.main.getMainChar().getLevel(),Central.main.tracking.TRACK_EMBLEM_DAILY_BOOK);
            try
            {
               if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
               {
                  Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"SkillSet_ClaimScroll");
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
            }
         }
      }
      
      public function onShowGetReward(mc:MovieClip) : void
      {
         var obj:Object = null;
         var panelMC:MovieClip = mc["panelMC"];
         var holder:MovieClip = new MovieClip();
         var tooltip:String = "";
         var rewardName:String = "";
         holder = Central.main.getLib("wisdomScroll");
         GF.removeAllChild(panelMC["rewardIcon"]["iconHolder"]);
         panelMC["rewardIcon"]["iconHolder"].addChild(holder);
         Central.main.getMainChar().addInventory(InventoryData.TYPE_ESSENCE,"item503");
         tooltip = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_ESSENCE,"item503");
         obj = Central.main.ESSENCE_DATA.find("item503");
         if(obj)
         {
            rewardName = obj.name;
         }
         Central.main.showDynamicTooltip(panelMC["rewardIcon"],String("<font size=\'16\'>" + tooltip + "</font>"),true);
         panelMC["titleTxt"].text = this.langArr[12];
         panelMC["subTitleTxt"].text = this.langArr[13];
         Central.main.initButton(panelMC["btnOk"],this.exitGetReward,ButtonData.OK);
         this.updatePanel();
      }
      
      private function exitGetReward(evt:MouseEvent = null) : void
      {
         this["panel"]["popUpGetReward"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function showHelp(evt:MouseEvent) : void
      {
         var i:uint = 0;
         var obj:Object = null;
         Out.debug(this,"showHelp");
         var skillDataTemp:Array = [];
         Out.debug(this,"showHelp :: evt.currentTarget.parent >> " + evt.currentTarget.parent);
         Out.debug(this,"showHelp :: evt.currentTarget.parent.name >> " + evt.currentTarget.parent.name);
         switch(evt.currentTarget.parent.name)
         {
            case "tab1":
               skillDataTemp = this.WIND_SKILL;
               this.selectedSkillType = SkillData.TYPE_WIND;
               break;
            case "tab2":
               skillDataTemp = this.FIRE_SKILL;
               this.selectedSkillType = SkillData.TYPE_FIRE;
               break;
            case "tab3":
               skillDataTemp = this.LIGHTING_SKILL;
               this.selectedSkillType = SkillData.TYPE_LIGHTNING;
               break;
            case "tab4":
               skillDataTemp = this.EARTH_SKILL;
               this.selectedSkillType = SkillData.TYPE_EARTH;
               break;
            case "tab5":
               skillDataTemp = this.WATER_SKILL;
               this.selectedSkillType = SkillData.TYPE_WATER;
         }
         Out.debug(this,"showHelp :: this.skillDataTemp.length >> " + skillDataTemp.length);
         this.selectedSkillArr = [];
         for(i = 0; i < skillDataTemp.length; i++)
         {
            obj = null;
            if(Central.main.SKILL_DATA[skillDataTemp[i]])
            {
               obj = Central.main.SKILL_DATA[skillDataTemp[i]];
            }
            if(obj)
            {
               this.selectedSkillArr.push(obj);
            }
         }
         Out.debug(this,"showHelp :: this.selectedSkillArr.length >> " + this.selectedSkillArr.length);
         this.curPage = 1;
         this["panel"]["helpMc"].gotoAndPlay("show");
      }
      
      public function onSkillList(mc:MovieClip) : void
      {
         Out.debug(this,"onSkillList");
         mc = mc["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hideHelpMc);
         mc["skillTypeIcon"].gotoAndStop(this.selectedSkillType);
         mc["skillNumTxt"].text = String(this.langArr[28]).replace("[X]",this.selectedSkillArr.length);
         switch(this.selectedSkillType)
         {
            case SkillData.TYPE_WIND:
               mc["titleTxt"].text = this.langArr[20];
               break;
            case SkillData.TYPE_FIRE:
               mc["titleTxt"].text = this.langArr[21];
               break;
            case SkillData.TYPE_LIGHTNING:
               mc["titleTxt"].text = this.langArr[22];
               break;
            case SkillData.TYPE_WATER:
               mc["titleTxt"].text = this.langArr[23];
               break;
            case SkillData.TYPE_EARTH:
               mc["titleTxt"].text = this.langArr[24];
         }
         this.updateSkillList();
      }
      
      private function hideHelpMc(evt:MouseEvent = null) : void
      {
         var mc:MovieClip = this["panel"]["helpMc"];
         mc.gotoAndPlay("exit");
      }
      
      private function clearSkillList() : void
      {
         var mc:MovieClip = null;
         Out.debug(this,"clearSkillList");
         var i:uint = 0;
         for(i = 0; i < this.SKILL_PER_PAGE; i++)
         {
            mc = this["panel"]["helpMc"]["panel"]["skill" + i];
            mc.visible = false;
            Central.main.hideDynamicTooltip(mc);
         }
      }
      
      public function updateSkillList() : void
      {
         var i:* = undefined;
         var j:uint = 0;
         var finalItemNumber:uint = 0;
         var icon:MovieClip = null;
         var skillListMc:MovieClip = null;
         var tooltipStr:String = null;
         Out.debug(this,"updateSkillList");
         var mc:MovieClip = this["panel"]["helpMc"]["panel"];
         var btnSeq:uint = 0;
         this.clearSkillList();
         this.totalPage = Math.ceil(this.selectedSkillArr.length / this.SKILL_PER_PAGE);
         finalItemNumber = this.curPage * this.SKILL_PER_PAGE;
         if(this.selectedSkillArr.length < finalItemNumber)
         {
            finalItemNumber = this.selectedSkillArr.length;
         }
         btnSeq = 0;
         for(i = (this.curPage - 1) * this.SKILL_PER_PAGE; i < finalItemNumber; i++)
         {
            skillListMc = mc["skill" + btnSeq];
            skillListMc.visible = true;
            icon = Central.main.getLib(this.selectedSkillArr[i].swfName);
            icon.scaleX = this.ICON_SCALE;
            icon.scaleY = this.ICON_SCALE;
            skillListMc["iconHolder"].addChild(icon);
            tooltipStr = TooltipData.getItemTooltip(TooltipData.TOOLTIP_TYPE_SKILL,this.selectedSkillArr[i].id);
            Central.main.showDynamicTooltip(skillListMc,String("<font size=\'16\'>" + tooltipStr + "</font>"));
            btnSeq++;
         }
         if(this.totalPage == 0)
         {
            mc["pageTxt"].text = "";
         }
         else
         {
            mc["pageTxt"].text = this.curPage + "/" + this.totalPage;
         }
         mc["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         mc["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
      }
      
      private function changePage(evt:MouseEvent) : void
      {
         Out.debug(this,"changePage");
         switch(evt.currentTarget.name)
         {
            case "btnNextPage":
               ++this.curPage;
               if(this.curPage > this.totalPage)
               {
                  this.curPage = this.totalPage;
                  Central.main.showInfo(Central.main.langLib.get(58));
                  return;
               }
               break;
            case "btnPrevPage":
               --this.curPage;
               if(this.curPage <= 0)
               {
                  this.curPage = 1;
                  Central.main.showInfo(Central.main.langLib.get(57));
                  return;
               }
         }
         this.updateSkillList();
      }
      
      private function showUpgradePage(evt:MouseEvent) : void
      {
         Out.debug(this,"showUpgradePage");
         Central.main.showUpgradeAccount(this.langArr[9],"CreateChar");
      }
      
      private function gotoClaimSkill(evt:MouseEvent) : void
      {
         var i:uint = 0;
         var obj:Object = null;
         Out.debug(this,"gotoClaimSkill");
         var skillDataTemp:Array = [];
         switch(evt.currentTarget.parent.name)
         {
            case "tab1":
               skillDataTemp = this.WIND_SKILL;
               this.selectedSkillType = SkillData.TYPE_WIND;
               break;
            case "tab2":
               skillDataTemp = this.FIRE_SKILL;
               this.selectedSkillType = SkillData.TYPE_FIRE;
               break;
            case "tab3":
               skillDataTemp = this.LIGHTING_SKILL;
               this.selectedSkillType = SkillData.TYPE_LIGHTNING;
               break;
            case "tab4":
               skillDataTemp = this.EARTH_SKILL;
               this.selectedSkillType = SkillData.TYPE_EARTH;
               break;
            case "tab5":
               skillDataTemp = this.WATER_SKILL;
               this.selectedSkillType = SkillData.TYPE_WATER;
         }
         Out.debug(this,"gotoClaimSkill :: this.skillDataTemp.length >> " + skillDataTemp.length);
         this.selectedSkillClaimArr = [];
         for(i = 0; i < skillDataTemp.length; i++)
         {
            obj = null;
            if(Central.main.SKILL_DATA[skillDataTemp[i]])
            {
               obj = Central.main.SKILL_DATA[skillDataTemp[i]];
            }
            if(obj)
            {
               this.selectedSkillClaimArr.push(obj);
            }
         }
         Out.debug(this,"gotoClaimSkill :: this.selectedSkillArr.length >> " + this.selectedSkillClaimArr.length);
         Central.main.showConfirmation(this.langArr[18],this.confirmClaimSkill,new Function());
      }
      
      private function confirmClaimSkill(evt:MouseEvent = null) : void
      {
         Out.debug(this,"confirmClaimSkill");
         Out.debug(this,"confirmClaimSkill :: this.selectedSkillType>> " + this.selectedSkillType);
         var hash:String = "item503";
         Central.main.showAmfLoading();
         if(this.count > 0)
         {
            Central.main.amfClient.service("CharacterDAO.learnFullSkillSet",[Central.main.account.getAccountSessionKey(),"item503",this.selectedSkillType,Central.main.getHash(String(hash))],this.claimSkillResponse);
         }
      }
      
      private function claimSkillResponse(response:Object) : void
      {
         var i:int = 0;
         Out.debug(this,"claimSkillResponse");
         Central.main.hideAmfLoading();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.getMainChar().removeInventory(InventoryData.TYPE_ESSENCE,"item503");
            Central.main.getMainChar().checkSkill("skill" + response.learn_skill_id[response.learn_skill_id.length - 1]);
            --this.count;
            for(i = 0; i < response.learn_skill_id.length; i++)
            {
               Central.main.getMainChar().addInventory(InventoryData.TYPE_SKILL,"skill" + response.learn_skill_id[i]);
            }
            switch(this.selectedSkillType)
            {
               case SkillData.TYPE_WIND:
                  Central.main.showInfo(this.langArr[25] + this.langArr[20]);
                  break;
               case SkillData.TYPE_FIRE:
                  Central.main.showInfo(this.langArr[25] + this.langArr[21]);
                  break;
               case SkillData.TYPE_LIGHTNING:
                  Central.main.showInfo(this.langArr[25] + this.langArr[22]);
                  break;
               case SkillData.TYPE_WATER:
                  Central.main.showInfo(this.langArr[25] + this.langArr[23]);
                  break;
               case SkillData.TYPE_EARTH:
                  Central.main.showInfo(this.langArr[25] + this.langArr[24]);
            }
            this.updatePanel();
            Central.main.tracking.generalTrack(Central.main.tracking.TRACK_EMBLEM_DAILY,Central.main.tracking.TRACK_EMBLEM_DAILY_CLAIMSET + "_" + this.selectedSkillType,Central.main.tracking.TRACK_EMBLEM_DAILY_BOOKUSED);
            try
            {
               if(Central.main.getMainChar().getLevel() == 1 || Central.main.getMainChar().getLevel() == 2)
               {
                  Central.main.tracking.generalTrack(String("Lv" + Central.main.getMainChar().getLevel() + "_dropout"),"SkillSet_Claim_" + this.selectedSkillType);
               }
            }
            catch(err:Error)
            {
               Out.error(this,"TRACKING :: LV1 TRACK >> " + err.message);
            }
         }
      }
      
      private function showPaymentGateway(evt:MouseEvent) : void
      {
         Central.main.gotoPaymentGateway();
      }
      
      private function hasUpgradedSkill(Group_id:String) : Boolean
      {
         var upgradeSkillDataArr:Array = Central.main.SKILL_DATA_ARR;
         var upgradeSkillArr:Array = [];
         var i:int = 0;
         for(i = 0; i < upgradeSkillDataArr.length; i++)
         {
            if(upgradeSkillDataArr[i].upgrade_group == Group_id)
            {
               upgradeSkillArr.push(upgradeSkillDataArr[i]);
            }
         }
         for(i = 0; i < upgradeSkillArr.length; i++)
         {
            if(Central.main.getMainChar().hasSkill(upgradeSkillArr[i].id))
            {
               Out.debug(this,"hasUpgradedSkill :: learned");
               return true;
            }
         }
         return false;
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
      }
      
      internal function frame10() : *
      {
         this.onShow(this);
      }
      
      internal function frame17() : *
      {
         this.stop();
      }
      
      internal function frame30() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

