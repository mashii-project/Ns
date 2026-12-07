package ninjasaga.linkage
{
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Toolkit;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol54")]
   public class WelcomePackage2014 extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var langArr:Array;
      
      private var curPage:int = Central.main.showWelcomePackagePage;
      
      private var newbieArr:Array = ["token100","skill62","back459","wpn523","hair183","set1776","gold5000"];
      
      private var geninArr:Array = ["token200","pet5","skill90","back460","item519_5","item505_5","item824_10","item42_5","item46_5","gold10000"];
      
      private var EmblemArr:Array = ["emblem","token500","pet1","skill57","skill139","back461","wpn40","hair195","set1774","item519_5","item505_5","item824_10","item42_5","item46_5","gold20000"];
      
      private const CHAR_GENDER:int = int(Central.main.getMainChar().getGender());
      
      public function WelcomePackage2014()
      {
         super();
         addFrameScript(0,this.frame1,5,this.frame6,8,this.frame9,28,this.frame29);
         this.langArr = Central.main.langLib.get(1863);
      }
      
      public function show(param1:String = null) : void
      {
         var _frame:String = param1;
         if(Central.main.showWelcomePackageAfterShop != 0)
         {
            Central.main.amfClient.service("SmallEvent.gotoWelcomePackageLink",[Account.getAccountSessionKey(),1],function(param1:Object):*
            {
               if(Central.main.validateAmfResponse(param1))
               {
                  return;
               }
            });
         }
         if(this.curPage > 2)
         {
            this.curPage = 1;
         }
         else if(this.curPage < 1)
         {
            this.curPage = 1;
         }
         else
         {
            this.curPage = this.curPage;
         }
         if(this.CHAR_GENDER == 0)
         {
            this.newbieArr = ["token100","skill62","back459","wpn523","hair183","set1776","gold5000"];
            this.geninArr = ["token200","pet5","skill90","back460","item519_5","item505_5","item824_10","item42_5","item46_5","gold10000"];
            this.EmblemArr = ["emblem","token500","pet1","skill57","skill139","back461","wpn40","hair195","set1774","item519_5","item505_5","item824_10","item42_5","item46_5","gold20000"];
         }
         else
         {
            this.newbieArr = ["token100","skill62","back459","wpn523","hair184","set1777","gold5000"];
            this.geninArr = ["token200","pet5","skill90","back460","item519_5","item505_5","item824_10","item42_5","item46_5","gold10000"];
            this.EmblemArr = ["emblem","token500","pet1","skill57","skill139","back461","wpn40","hair196","set1775","item519_5","item505_5","item824_10","item42_5","item46_5","gold20000"];
         }
         this.gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(param1:MovieClip) : void
      {
         param1 = param1["panel"];
         if(!param1["btnClose"].hasEventListener(MouseEvent.CLICK))
         {
            param1["btnClose"].addEventListener(MouseEvent.CLICK,this.hide);
         }
         this.updatePage();
      }
      
      private function gotoWebsite(param1:MouseEvent = null) : void
      {
         var evt:MouseEvent = param1;
         var btnName:String = evt.currentTarget.name;
         if(Central.main.showWelcomePackageAfterShop == 0)
         {
            Central.main.amfClient.service("SmallEvent.gotoWelcomePackageLink",[Account.getAccountSessionKey(),4],function(param1:Object):*
            {
               if(Central.main.validateAmfResponse(param1))
               {
                  return;
               }
            });
         }
         else
         {
            Central.main.amfClient.service("SmallEvent.gotoWelcomePackageLink",[Account.getAccountSessionKey(),2],function(param1:Object):*
            {
               if(Central.main.validateAmfResponse(param1))
               {
                  return;
               }
            });
         }
         switch(btnName)
         {
            case "newStartBtn":
               if(Central.main.getMainChar().getLevel() <= 10)
               {
                  Central.main.callJS("starterPackage",0);
               }
               else if(Central.main.getMainChar().getLevel() <= 20)
               {
                  Central.main.callJS("starterPackage",1);
               }
               break;
            case "btnEmblem":
               Central.main.callJS("starterPackage",2);
         }
      }
      
      public function hide(param1:MouseEvent = null) : void
      {
         Central.main.showWelcomePackagePage = 1;
         if(Central.main.showWelcomePackageAfterShop == 0)
         {
            Central.main.showWelcomePackageAfterShop = -1;
         }
         this.gotoAndPlay("exit");
      }
      
      private function initData() : void
      {
         var _loc2_:* = undefined;
         var _loc1_:MovieClip = this["panel"];
         _loc1_.gotoAndStop(this.curPage);
         _loc1_["titleTxt"].text = this.langArr[0];
         _loc1_["onlyOne"].text = this.langArr[6];
         _loc1_["leftDecTxt"].text = this.langArr[4];
         _loc1_["rightDecTxt"].text = this.langArr[8];
         if(this.curPage == 1)
         {
            _loc2_ = 0;
            while(_loc2_ < 12)
            {
               _loc1_["IconMc0_" + _loc2_]["amountTxt"].visible = false;
               _loc1_["IconMc0_" + _loc2_]["skillIcon"].visible = false;
               _loc1_["IconMc0_" + _loc2_]["rewardIcon"].visible = false;
               GF.removeAllChild(_loc1_["IconMc0_" + _loc2_]["rewardIcon"]["iconHolder"]);
               _loc2_++;
            }
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < 15)
            {
               _loc1_["IconMc1_" + _loc2_]["amountTxt"].visible = false;
               _loc1_["IconMc1_" + _loc2_]["skillIcon"].visible = false;
               _loc1_["IconMc1_" + _loc2_]["rewardIcon"].visible = false;
               GF.removeAllChild(_loc1_["IconMc1_" + _loc2_]["rewardIcon"]["iconHolder"]);
               _loc2_++;
            }
         }
      }
      
      private function updatePage() : void
      {
         var _loc2_:* = undefined;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         var _loc6_:Object = null;
         var _loc7_:Array = null;
         var _loc1_:MovieClip = this["panel"];
         this.initData();
         if(this.curPage == 1)
         {
            if(Central.main.getMainChar().getLevel() <= 10)
            {
               _loc1_["titleTxt"].text = this.langArr[1];
               _loc1_["totalValueTxt"].text = this.langArr[7].replace("[VALUE]","20");
               _loc1_["levelTet"].text = "LV 1-10";
               _loc2_ = 0;
               while(_loc2_ < this.newbieArr.length)
               {
                  _loc3_ = new Object();
                  _loc3_ = Toolkit.getDisplayData(this.newbieArr[_loc2_]);
                  if(_loc3_.type == "skill")
                  {
                     _loc1_["IconMc0_" + _loc2_]["skillIcon"].visible = true;
                     _loc1_["IconMc0_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc3_.mc);
                  }
                  else
                  {
                     _loc1_["IconMc0_" + _loc2_]["rewardIcon"].visible = true;
                     _loc1_["IconMc0_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc3_.mc);
                  }
                  Central.main.showDynamicTooltip(_loc1_["IconMc0_" + _loc2_],_loc3_.tooltip,true,true);
                  _loc2_++;
               }
            }
            else
            {
               _loc1_["titleTxt"].text = this.langArr[2];
               _loc1_["totalValueTxt"].text = this.langArr[7].replace("[VALUE]","50");
               _loc1_["levelTet"].text = "LV 11-20";
               _loc2_ = 0;
               while(_loc2_ < this.geninArr.length)
               {
                  _loc4_ = new Object();
                  _loc5_ = this.geninArr[_loc2_].split("_");
                  _loc4_ = Toolkit.getDisplayData(_loc5_[0]);
                  if(_loc4_.type == "skill")
                  {
                     _loc1_["IconMc0_" + _loc2_]["skillIcon"].visible = true;
                     _loc1_["IconMc0_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc4_.mc);
                  }
                  else
                  {
                     _loc1_["IconMc0_" + _loc2_]["rewardIcon"].visible = true;
                     _loc1_["IconMc0_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc4_.mc);
                     if(_loc4_.type == "item" || _loc4_.type == "essence" || _loc4_.type == "currency")
                     {
                        _loc1_["IconMc0_" + _loc2_]["amountTxt"].visible = true;
                        _loc1_["IconMc0_" + _loc2_]["amountTxt"].text = "x" + _loc5_[1];
                     }
                  }
                  Central.main.showDynamicTooltip(_loc1_["IconMc0_" + _loc2_],_loc4_.tooltip,true,true);
                  _loc2_++;
               }
            }
            Central.main.initButton(_loc1_["newStartBtn"],this.gotoWebsite,this.langArr[5].replace("[VALUE]","0.99"));
         }
         else
         {
            _loc1_["titleTxt"].text = this.langArr[3];
            _loc1_["totalValueTxt"].text = this.langArr[7].replace("[VALUE]","100");
            _loc1_["levelTet"].text = "LV 1-20";
            _loc2_ = 0;
            while(_loc2_ < this.EmblemArr.length)
            {
               _loc6_ = new Object();
               _loc7_ = this.EmblemArr[_loc2_].split("_");
               _loc6_ = Toolkit.getDisplayData(_loc7_[0]);
               if(_loc6_.type == "skill")
               {
                  _loc1_["IconMc1_" + _loc2_]["skillIcon"].visible = true;
                  _loc1_["IconMc1_" + _loc2_]["skillIcon"]["iconHolder"].addChild(_loc6_.mc);
               }
               else
               {
                  _loc1_["IconMc1_" + _loc2_]["rewardIcon"].visible = true;
                  _loc1_["IconMc1_" + _loc2_]["rewardIcon"]["iconHolder"].addChild(_loc6_.mc);
                  if(_loc6_.type == "item" || _loc6_.type == "essence" || _loc6_.type == "currency")
                  {
                     _loc1_["IconMc1_" + _loc2_]["amountTxt"].visible = true;
                     _loc1_["IconMc1_" + _loc2_]["amountTxt"].text = "x" + _loc7_[1];
                  }
               }
               Central.main.showDynamicTooltip(_loc1_["IconMc1_" + _loc2_],_loc6_.tooltip,true,true);
               _loc2_++;
            }
            Central.main.initButton(_loc1_["btnEmblem"],this.gotoWebsite,this.langArr[5].replace("[VALUE]","19.99"));
         }
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame6() : *
      {
         this.onShow(this);
      }
      
      internal function frame9() : *
      {
         this.stop();
      }
      
      internal function frame29() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

