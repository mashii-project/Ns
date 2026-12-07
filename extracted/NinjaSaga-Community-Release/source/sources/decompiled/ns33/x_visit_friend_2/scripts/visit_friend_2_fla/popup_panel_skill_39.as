package visit_friend_2_fla
{
   import adobe.utils.*;
   import flash.accessibility.*;
   import flash.desktop.*;
   import flash.display.*;
   import flash.errors.*;
   import flash.events.*;
   import flash.external.*;
   import flash.filters.*;
   import flash.geom.*;
   import flash.globalization.*;
   import flash.media.*;
   import flash.net.*;
   import flash.net.drm.*;
   import flash.printing.*;
   import flash.profiler.*;
   import flash.sampler.*;
   import flash.sensors.*;
   import flash.system.*;
   import flash.text.*;
   import flash.text.engine.*;
   import flash.text.ime.*;
   import flash.ui.*;
   import flash.utils.*;
   import flash.xml.*;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol462")]
   public dynamic class popup_panel_skill_39 extends MovieClip
   {
      
      public var btnClosePreview:SimpleButton;
      
      public var lvTick:MovieClip;
      
      public var btnTab5:MovieClip;
      
      public var warnIcon:MovieClip;
      
      public var lvAlert:MovieClip;
      
      public var depTick:MovieClip;
      
      public var levelMC:MovieClip;
      
      public var cooldownTxt:TextField;
      
      public var descriptionTxt:TextField;
      
      public var btnPreview:MovieClip;
      
      public var lbl_genjutsu:TextField;
      
      public var cpTxt:TextField;
      
      public var skillTypeIcon:MovieClip;
      
      public var pageTxt:TextField;
      
      public var btnPrevPage:SimpleButton;
      
      public var requireTxt:TextField;
      
      public var iconChakra:MovieClip;
      
      public var btnNextPage:SimpleButton;
      
      public var lbl_taijutsu:TextField;
      
      public var cloudMC:MovieClip;
      
      public var skill_1:MovieClip;
      
      public var btnBuy:MovieClip;
      
      public var btnClose:SimpleButton;
      
      public var btnReplay:MovieClip;
      
      public var skill_2:MovieClip;
      
      public var titleTxt2:TextField;
      
      public var warnTxt:TextField;
      
      public var skill_3:MovieClip;
      
      public var trainingIcon:MovieClip;
      
      public var iconMC:MovieClip;
      
      public var skill_4:MovieClip;
      
      public var skillHolderMc:MovieClip;
      
      public var depAlert:MovieClip;
      
      public var iconLv:MovieClip;
      
      public var skill_5:MovieClip;
      
      public var levelTxt:TextField;
      
      public var skill_6:MovieClip;
      
      public var schoolHolder2:MovieClip;
      
      public var btnEquip:MovieClip;
      
      public var learnedTxt:TextField;
      
      public var charLevelMC:MovieClip;
      
      public var schoolHolder3:MovieClip;
      
      public var embTick:MovieClip;
      
      public var ninjaEmblem:SimpleButton;
      
      public var healTxt:TextField;
      
      public var trainTimeTxt:TextField;
      
      public var healIcon:MovieClip;
      
      public var iconCooldown:MovieClip;
      
      public var btnTab1:MovieClip;
      
      public var lbl_ninjutsu:TextField;
      
      public var schoolHolder1:MovieClip;
      
      public var iconMC2:MovieClip;
      
      public var btnTab2:MovieClip;
      
      public var embAlert:MovieClip;
      
      public var damageTxt:TextField;
      
      public var nameTxt:TextField;
      
      public var btnTab3:MovieClip;
      
      public var btnResetSkill:MovieClip;
      
      public var damageIcon:MovieClip;
      
      public var btnTab4:MovieClip;
      
      public function popup_panel_skill_39()
      {
         addFrameScript(0,this.frame1,4,this.frame5,7,this.frame8);
         super();
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame5() : *
      {
         MovieClip(parent).onLearn(this);
      }
      
      internal function frame8() : *
      {
         MovieClip(parent).onPreview(this);
      }
   }
}

