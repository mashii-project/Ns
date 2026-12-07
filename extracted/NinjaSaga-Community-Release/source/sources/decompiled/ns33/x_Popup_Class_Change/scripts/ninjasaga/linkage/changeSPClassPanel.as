package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.filters.GlowFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Data;
   import ninjasaga.data.Timeline;
   import ninjasaga.data.TooltipData;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol199")]
   public class changeSPClassPanel extends MovieClip
   {
      
      private static var CLASS_BTN_NAME_ARR:Array = ["select_info","select_surprise","select_perceive","select_attack","select_heal"];
      
      private static var CLASS_SKILL_ARR:Array = ["skill2002","skill2004","skill2001","skill2003","skill2000"];
      
      public var panelMC:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var brightnessFilter:ColorMatrixFilter = CreateFilter.getBrightnessFilter(0.1);
      
      private var glowFilter:GlowFilter = CreateFilter.getGlowFilter({"strength":12});
      
      private var goldFilter:GlowFilter = CreateFilter.getGlowFilter({
         "color":16763904,
         "strength":100
      });
      
      private var EXAM_SPECIAL_JOUNIN_ARR:Array;
      
      private var skillArr:Array = [];
      
      private var curClass:uint = 0;
      
      private var orgClass:int;
      
      private var isEmblem:Boolean;
      
      private var langArr:Array;
      
      private var price:Array = [1000,2000];
      
      private var changeClassPrice:int;
      
      protected var langLibArr:Array = new Array();
      
      private var currentSelectId:int = -1;
      
      public function changeSPClassPanel()
      {
         this.EXAM_SPECIAL_JOUNIN_ARR = [Data.EXAM_SPECIAL_JOUNIN_ARR_EASY,Data.EXAM_SPECIAL_JOUNIN_ARR];
         super();
         addFrameScript(0,this.frame1,14,this.frame15,34,this.frame35,44,this.frame45);
         this.langArr = Central.main.langLib.get(1770);
         this.isEmblem = Central.main.account.getAccountType() == Central.main.account.PREMIUM;
         if(this.isEmblem)
         {
            this.changeClassPrice = this.price[0];
         }
         else
         {
            this.changeClassPrice = this.price[1];
         }
      }
      
      public function show(_frame:String = null) : void
      {
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(mc:MovieClip) : void
      {
         var i:* = undefined;
         var j:uint = 0;
         Out.debug("Timmy","onShow");
         var skillDataArr:Array = Central.main.SKILL_DATA_ARR;
         for(i = 0; i < 5; i++)
         {
            for(j = 0; j < skillDataArr.length; j++)
            {
               if(skillDataArr[j].id == CLASS_SKILL_ARR[i])
               {
                  this.skillArr.push(skillDataArr[j]);
               }
            }
         }
         mc["panelMC"]["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         mc["panelMC"]["titleTxt"].text = this.langArr[0];
         mc["panelMC"]["displayTxt"].htmlText = this.langArr[2];
         mc["panelMC"]["displayTxt2"].visible = false;
         Central.main.initButton(mc["panelMC"]["btnComfirm"],this.gotoConfirmClass,ButtonData.CHANGE);
         Central.main.disableButton(mc["panelMC"]["btnComfirm"],this.gotoConfirmClass,ButtonData.CHANGE);
         mc["panelMC"]["btnComfirm"].filters = [this.dimFilter];
         this.updateClassIcon();
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      public function onCloseBlockToughMc(mc:MovieClip) : void
      {
         var i:int = 0;
         Out.debug("Timmy","mc_blockTough");
         Out.debug("Timmy","mc name : " + mc.name);
         mc["mc_blockTough"].visible = false;
         for(i = 0; i < 5; i++)
         {
            if(mc[CLASS_BTN_NAME_ARR[i]].id == -1)
            {
               mc[CLASS_BTN_NAME_ARR[i]].filters = [this.dimFilter];
               mc["skillLearned_txt_" + this.orgClass].visible = true;
               mc["skillLearned_txt_" + this.orgClass].text = this.langArr[9];
            }
            else
            {
               mc["arrow_" + i].visible = true;
            }
         }
      }
      
      private function updateClassIcon() : void
      {
         var i:int = 0;
         var iconData:Object = null;
         this["panelMC"].gotoAndPlay("show");
         Out.debug("Timmy","control >>" + (Central.main.getMainChar().getData(DBCharacterData.CONTROL) - 1));
         this.orgClass = Central.main.getMainChar().getData(DBCharacterData.CONTROL) - 1;
         var mc:MovieClip = this["panelMC"];
         for(i = 0; i < 5; i++)
         {
            mc["arrow_" + i].visible = false;
            mc["skillLearned_txt_" + i].visible = false;
            if(i != this.orgClass)
            {
               iconData = TooltipData.getItemTooltip("skill_class",String(CLASS_SKILL_ARR[i]));
               mc[CLASS_BTN_NAME_ARR[i]]["classTitle"].text = this.langArr[4 + i];
               mc[CLASS_BTN_NAME_ARR[i]]["highlightMC"].visible = false;
               mc[CLASS_BTN_NAME_ARR[i]].addEventListener(MouseEvent.CLICK,this.changeClass);
               mc[CLASS_BTN_NAME_ARR[i]].addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverClassBtn);
               mc[CLASS_BTN_NAME_ARR[i]].addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutClassBtn);
               mc[CLASS_BTN_NAME_ARR[i]].addEventListener(MouseEvent.MOUSE_MOVE,this.mouseMoveClassBtn);
               mc[CLASS_BTN_NAME_ARR[i]].thisType = i + 1;
               mc[CLASS_BTN_NAME_ARR[i]].id = i + 1;
               Central.main.showDynamicTooltip(mc[CLASS_BTN_NAME_ARR[i]],String("<font size=\'16\'>" + iconData + "</font>"));
            }
            else
            {
               iconData = TooltipData.getItemTooltip("skill_class",String(CLASS_SKILL_ARR[i]));
               mc[CLASS_BTN_NAME_ARR[i]]["classTitle"].text = this.langArr[4 + i];
               mc[CLASS_BTN_NAME_ARR[i]]["highlightMC"].visible = false;
               mc[CLASS_BTN_NAME_ARR[i]].thisType = i + 1;
               mc[CLASS_BTN_NAME_ARR[i]].id = -1;
               Central.main.showDynamicTooltip(mc[CLASS_BTN_NAME_ARR[i]],String("<font size=\'16\'>" + iconData + "</font>"));
            }
         }
      }
      
      private function changeClass(evt:MouseEvent = null) : void
      {
         var i:uint = 0;
         var mc:MovieClip = this["panelMC"];
         mc["btnComfirm"].filters = null;
         this.curClass = evt.currentTarget.thisType;
         trace("this.curClass>>>>" + this.curClass);
         for(i = 0; i < 5; i++)
         {
            if(mc[CLASS_BTN_NAME_ARR[i]].id != -1)
            {
               if(this.curClass == i + 1)
               {
                  if(mc[CLASS_BTN_NAME_ARR[i]].hasEventListener(MouseEvent.CLICK))
                  {
                     mc[CLASS_BTN_NAME_ARR[i]].removeEventListener(MouseEvent.CLICK,this.changeClass);
                  }
                  mc[CLASS_BTN_NAME_ARR[i]].gotoAndStop(3);
                  mc[CLASS_BTN_NAME_ARR[i]]["highlightMC"].visible = true;
               }
               else
               {
                  if(!mc[CLASS_BTN_NAME_ARR[i]].hasEventListener(MouseEvent.CLICK))
                  {
                     mc[CLASS_BTN_NAME_ARR[i]].addEventListener(MouseEvent.CLICK,this.changeClass);
                  }
                  this.enableButton(mc[CLASS_BTN_NAME_ARR[i]],this.changeClass,null);
                  mc[CLASS_BTN_NAME_ARR[i]]["highlightMC"].visible = false;
                  mc[CLASS_BTN_NAME_ARR[i]].filters = null;
               }
            }
         }
         if(!mc["btnComfirm"].hasEventListener(MouseEvent.CLICK))
         {
            this.enableButton(mc["btnComfirm"],this.gotoConfirmClass,ButtonData.CHANGE);
         }
      }
      
      private function gotoConfirmClass(evt:MouseEvent = null) : void
      {
         Out.debug("Timmy","confirm curClass>>>>>" + this.curClass);
         this.currentSelectId = this.curClass;
         this.showConfirm();
      }
      
      private function showConfirm() : void
      {
         this["panelMC"]["showPopupConfirmMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowConfirmPopup(mc:MovieClip) : void
      {
         Out.debug(this,"OnShowPopup");
         mc = mc["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hideConfirmPopup);
         mc["btnOk"].addEventListener(MouseEvent.CLICK,this.confirmedChangeClass);
         mc["oldClassTxt"].text = this.langArr[14];
         mc["newClassTxt"].text = this.langArr[15];
         mc["detailTxt"].text = this.langArr[13].replace("[oldClassName]",this.langArr[4 + this.orgClass]).replace("[newClassName]",this.langArr[3 + this.currentSelectId]);
         mc["newClass"]["icon"].gotoAndStop(this.currentSelectId);
         mc["newClass"]["classIcon"].gotoAndStop(this.currentSelectId);
         mc["newClass"]["classTitle"].text = this.langArr[3 + this.currentSelectId];
         mc["oldClass"]["icon"].gotoAndStop(1 + this.orgClass);
         mc["oldClass"]["classIcon"].gotoAndStop(1 + this.orgClass);
         mc["oldClass"]["classTitle"].text = this.langArr[4 + this.orgClass];
         mc["oldClass"]["highlightMC"].visible = false;
         mc["oldClass"].filters = [this.dimFilter];
         mc["skillLearned_txt"].text = this.langArr[9];
      }
      
      private function hideConfirmPopup(evt:MouseEvent = null) : void
      {
         Out.debug(this,"hidePopup");
         this["panelMC"]["showPopupConfirmMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function confirmedChangeClass(evt:MouseEvent) : void
      {
         this.hideConfirmPopup();
         this.showPopup();
      }
      
      private function showPopup() : void
      {
         this["panelMC"]["showPopupMc"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShowPopup(mc:MovieClip) : void
      {
         Out.debug(this,"OnShowPopup");
         mc = mc["panel"];
         mc["btnClose"].addEventListener(MouseEvent.CLICK,this.hidePopup);
         mc["btnOk"].addEventListener(MouseEvent.CLICK,this.confirmedPayToken);
         mc["detailTxt_1"].text = this.langArr[3];
         mc["detailTxt_2"].text = this.langArr[11];
         mc["tokenReauire"].text = this.langArr[12];
         mc["tokenAmount"].text = this.changeClassPrice;
      }
      
      private function hidePopup(evt:MouseEvent) : void
      {
         Out.debug(this,"hidePopup");
         this["panelMC"]["showPopupMc"].gotoAndPlay(Timeline.EXIT);
      }
      
      private function confirmedPayToken(evt:MouseEvent) : void
      {
         if(Account.getAccountBalance() < this.changeClassPrice)
         {
            Central.main.getGoldToken(Central.main.langLib.get(1405),Central.main.gotoPaymentGateway,"token");
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("CharacterDAO.SJClassChange",[Central.main.account.getAccountSessionKey(),this.currentSelectId],this.getBuyResponse);
      }
      
      private function getBuyResponse(response:Object) : void
      {
         var itemId:String = null;
         var tmp:Array = null;
         var iconData:Object = null;
         var swfToLoad:Array = new Array();
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.getMainChar().foreClearClassSkillListArr();
            Central.main.account.balance = Central.main.account.getAccountBalance() - this.changeClassPrice;
            Central.main.getMainChar().updateData(DBCharacterData.CONTROL,this.currentSelectId);
            Central.main.getMainChar().setClassSkillListArr(CLASS_SKILL_ARR[this.currentSelectId - 1]);
            swfToLoad.push("swf/skills/" + Central.main.SKILL_DATA[CLASS_SKILL_ARR[this.currentSelectId - 1]].swfName + ".swf");
            Out.debug(this,"getBuyResponse :: swf path >> " + "swf/skills/" + Central.main.SKILL_DATA[CLASS_SKILL_ARR[this.currentSelectId - 1]].swfName + ".swf");
            Central.main.loadSwf(swfToLoad,this.updateSkillSwf);
            Central.main.updateMenu();
            Central.main.hideAmfLoading();
            this.hide();
         }
      }
      
      public function updateSkillSwf(_swfObj:Object = null, params:Object = null) : void
      {
         var skillMc:MovieClip = null;
         var skillList:Array = null;
         var i:int = 0;
         Central.main.getMainChar().clearClassSkillSwfArr();
         skillList = Central.main.getMainChar().getClassSkillListArr();
         for(i = 0; i < skillList.length; i++)
         {
            if(_swfObj != null)
            {
               if(!Central.skill.hasClassSkill(skillList[i]))
               {
                  Central.skill.setClassSkill(skillList[i],_swfObj["swf/skills/" + Central.main.SKILL_DATA[skillList[i]].swfName + ".swf"]);
               }
            }
            skillMc = Central.skill.getClassSkill(skillList[i]);
            Central.main.getMainChar().setClassSkillSwf(skillMc);
         }
         Central.main.getMainChar().customizeCharacter();
      }
      
      private function disableButton(btn:*, fn:Function, txt:String = null) : void
      {
         btn.stop();
         btn["clickMask"].buttonMode = false;
         btn.gotoAndStop(1);
         if(btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         btn.addEventListener(MouseEvent.MOUSE_OUT,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.removeEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         btn.addEventListener(MouseEvent.MOUSE_OVER,function(e:MouseEvent):*
         {
            e.currentTarget.gotoAndStop(1);
         });
         if(btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.removeEventListener(MouseEvent.CLICK,fn);
         }
         if(txt != null && txt != "")
         {
            btn["txt"].text = Central.main.langLib.btnTxt(txt);
         }
         btn.filters = [this.dimFilter];
      }
      
      private function enableButton(btn:*, fn:Function, txt:String = null) : void
      {
         btn.stop();
         btn["clickMask"].buttonMode = true;
         btn.gotoAndStop(1);
         if(!btn.hasEventListener(MouseEvent.MOUSE_OUT))
         {
            btn.addEventListener(MouseEvent.MOUSE_OUT,this.mouseOutEffect);
         }
         if(!btn.hasEventListener(MouseEvent.MOUSE_OVER))
         {
            btn.addEventListener(MouseEvent.MOUSE_OVER,this.mouseOverEffect);
         }
         if(!btn.hasEventListener(MouseEvent.CLICK))
         {
            btn.addEventListener(MouseEvent.CLICK,fn);
         }
         if(txt != null && txt != "")
         {
            btn["txt"].text = Central.main.langLib.btnTxt(txt);
         }
         btn.filters = null;
      }
      
      private function mouseOutEffect(evt:MouseEvent = null) : void
      {
         evt.currentTarget.gotoAndStop(1);
      }
      
      private function mouseOverEffect(evt:MouseEvent = null) : void
      {
         evt.currentTarget.gotoAndStop(2);
      }
      
      private function mouseOutClassBtn(evt:MouseEvent = null) : void
      {
         var t_type:uint = uint(evt.currentTarget.thisType);
         evt.currentTarget.gotoAndStop(1);
      }
      
      private function mouseOverClassBtn(evt:MouseEvent = null) : void
      {
         var t_type:uint = uint(evt.currentTarget.thisType);
         evt.currentTarget.gotoAndStop(2);
      }
      
      private function mouseMoveClassBtn(evt:MouseEvent = null) : void
      {
         var t_type:uint = uint(evt.currentTarget.thisType);
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame15() : *
      {
         this.onShow(this);
      }
      
      internal function frame35() : *
      {
         this.stop();
      }
      
      internal function frame45() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

