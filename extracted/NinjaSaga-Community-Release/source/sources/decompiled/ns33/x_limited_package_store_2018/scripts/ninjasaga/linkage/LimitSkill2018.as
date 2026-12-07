package ninjasaga.linkage
{
   import com.utils.CreateFilter;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.PanelBase;
   import ninjasaga.data.AppData;
   import ninjasaga.data.Timeline;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol236")]
   public class LimitSkill2018 extends PanelBase
   {
      
      public var panel:MovieClip;
      
      private var langArrIndex:int;
      
      private var packageItem:Array;
      
      private var rewardList:Array = [];
      
      private const FREE_TOKEN:Array = ["2499","1999"];
      
      private const EMBLEM_TOKEN:Array = ["1499","1199"];
      
      private var type:Array = ["one","two","three"];
      
      private var packageDataleft:Array;
      
      private var packageDataright:Array;
      
      private var packageIdForBuy:String;
      
      private var isEmblem:Boolean = Central.main.account.getAccountType() != Central.main.account.FREE;
      
      private var skill_inv:Array = [];
      
      private var countdownRemainTimeleft:int;
      
      private var countdownRemainTimeright:int;
      
      private var countdownTimeleft:Array = [];
      
      private var countdownTimeright:Array = [];
      
      private var countdownTimeCountingleft:EnergyRefillSystem = new EnergyRefillSystem();
      
      private var countdownTimeCountingright:EnergyRefillSystem = new EnergyRefillSystem();
      
      private var buyType:int;
      
      private var getNum:int = -1;
      
      private var discountTxt:int = 0;
      
      private var typeleft:int;
      
      private var typeright:int;
      
      private var haveleft:Boolean = false;
      
      private var haveright:Boolean = false;
      
      private var isFirstIn:Boolean = true;
      
      private var movei:String;
      
      private var moveiright:String;
      
      private var mcleft:MovieClip;
      
      private var mcright:MovieClip;
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      private var langArr:Array;
      
      public function LimitSkill2018()
      {
         addFrameScript(0,this.frame1,8,this.frame9,17,this.frame18,31,this.frame32);
         super();
      }
      
      override protected function setPanelContent() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Array = null;
         var _loc3_:Array = null;
         var _loc4_:Boolean = false;
         this.panelContent.arrA = [["textTitle"],this.isZh ? "神秘商人" : "Mysterious Merchant",["tokenTxt"],Central.main.extraData.totalToken + "(" + Account.getAccountBalance() + ")"];
         this.panelContent.arrB = [["getMoreBtn"],Central.main.gotoPaymentGateway,"",true];
         this.panelContent.arrE = [];
         this.panelContent.arrC = [["closeBtn"],this.hide,true,["emblemBtnleft"],Central.main.gotoPaymentGateway,true,["emblemBtnright"],Central.main.gotoPaymentGateway,true];
         this.panelContent.arrG = [];
         var _loc5_:int = 0;
         var _loc6_:Array = new Array();
         var _loc7_:Array = new Array();
         var _loc8_:Array = new Array();
         var _loc9_:Array = new Array();
         if(this.haveleft == true)
         {
            _loc5_ = 0;
            while(_loc5_ < this.packageDataleft.length)
            {
               if(this.typeleft == 1)
               {
                  this.mcleft = this.mc["leftone"];
                  this.movei = "leftone";
               }
               else if(this.typeleft == 2)
               {
                  if(this.packageDataleft.length == 2)
                  {
                     this.mcleft = this.mc["twoboxleft"];
                     this.movei = "twoboxleft";
                  }
                  else if(this.packageDataleft.length == 3)
                  {
                     this.mcleft = this.mc["threeboxleft"];
                     this.movei = "threeboxleft";
                  }
                  else
                  {
                     this.mcleft = this.mc["fourboxleft"];
                     this.movei = "fourboxleft";
                  }
               }
               else if(this.typeleft == 3)
               {
                  if(this.packageDataleft.length == 2)
                  {
                     this.mcleft = this.mc["twoboxupdateleft"];
                     this.movei = "twoboxupdateleft";
                  }
                  else if(this.packageDataleft.length == 3)
                  {
                     this.mcleft = this.mc["threeboxupdateleft"];
                     this.movei = "threeboxupdateleft";
                  }
                  else
                  {
                     this.mcleft = this.mc["fourboxupdateleft"];
                     this.movei = "fourboxupdateleft";
                  }
               }
               _loc2_ = this.packageDataleft[_loc5_].id.split("_");
               _loc2_[1] = this.packageDataleft[_loc5_].id;
               _loc1_ = Central.main.SKILL_DATA["skill" + this.packageDataleft[_loc5_].id];
               Central.main.showIconData(this.mcleft["Item_" + _loc5_]["Icon_0"],"skill" + this.packageDataleft[_loc5_].id,"1",true);
               this.mcleft["Item_" + _loc5_]["skillName"].text = _loc1_.name;
               _loc3_ = this.packageDataleft[_loc5_].cost.split("_");
               trace("tmparray = " + _loc3_);
               this.mcleft["Item_" + _loc5_]["skill"]["price_1"].text = String(_loc3_[1]);
               this.mcleft["Item_" + _loc5_]["skill"]["price_2"].text = String(_loc3_[0]);
               _loc4_ = true;
               if(this.packageDataleft.length > 1 && _loc5_ > 0 && this.typeleft == 3)
               {
                  trace("skill = " + this.packageDataleft[_loc5_ - 1 < 0 ? 0 : _loc5_ - 1].id);
                  _loc9_[1] = this.packageDataleft[_loc5_ - 1].id;
                  _loc4_ = Boolean(Central.main.getMainChar().hasSkill("skill" + _loc9_[1]));
                  trace("bool = " + _loc4_);
               }
               this.panelContent.arrA.push([this.movei,"Item_" + _loc5_,"skill","free1"],this.isZh ? "普通用戶" : "Free User");
               this.panelContent.arrA.push([this.movei,"Item_" + _loc5_,"skill","emb1"],this.isZh ? "高級用戶" : "Emblem User");
               this.panelContent.arrB.push([this.movei,"Item_" + _loc5_,"skill","buyBtn_1","buyBtn_1"],this.buyPackage,this.isZh ? "購買" : "Buy",Central.main.account.getAccountBalance() >= _loc3_[1] && _loc4_);
               this.panelContent.arrB.push([this.movei,"Item_" + _loc5_,"skill","buyBtn_2","buyBtn_1"],this.buyPackage,this.isZh ? "購買" : "Buy",Central.main.account.getAccountBalance() >= _loc3_[0] && _loc4_);
               this.panelContent.arrB.push([this.movei,"Item_" + _loc5_,"skill","getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true);
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill","buyBtn_1"],!this.isEmblem);
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill","buyBtn_2"],this.isEmblem);
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill","getEmblemBtn"],!this.isEmblem);
               this.skill_inv = [];
               trace("!(i > this.getNum) = " + (_loc5_ <= this.getNum));
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],_loc5_ <= this.getNum);
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],_loc5_ > this.getNum);
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + this.packageDataleft[_loc5_].id));
               this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + this.packageDataleft[_loc5_].id));
               if(this.typeleft == 3)
               {
                  if(this.packageDataleft.length == 2 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataleft[1].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]));
                  }
                  else if(this.packageDataleft.length == 2 && _loc5_ == 1)
                  {
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
                  else if(this.packageDataleft.length == 3 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataleft[1].id;
                     _loc7_[1] = this.packageDataleft[2].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                  }
                  else if(this.packageDataleft.length == 3 && _loc5_ == 1)
                  {
                     _loc6_[1] = this.packageDataleft[0].id;
                     _loc7_[1] = this.packageDataleft[2].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                  }
                  else if(this.packageDataleft.length == 3 && _loc5_ == 2)
                  {
                     _loc6_[1] = this.packageDataleft[0].id;
                     _loc7_[1] = this.packageDataleft[1].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
                  else if(this.packageDataleft.length == 4 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataleft[1].id;
                     _loc7_[1] = this.packageDataleft[2].id;
                     _loc8_[1] = this.packageDataleft[3].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataleft.length == 4 && _loc5_ == 1)
                  {
                     _loc6_[1] = this.packageDataleft[0].id;
                     _loc7_[1] = this.packageDataleft[2].id;
                     _loc8_[1] = this.packageDataleft[3].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataleft.length == 4 && _loc5_ == 2)
                  {
                     _loc6_[1] = this.packageDataleft[0].id;
                     _loc7_[1] = this.packageDataleft[1].id;
                     _loc8_[1] = this.packageDataleft[3].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataleft.length == 4 && _loc5_ == 3)
                  {
                     _loc6_[1] = this.packageDataleft[0].id;
                     _loc7_[1] = this.packageDataleft[1].id;
                     _loc8_[1] = this.packageDataleft[2].id;
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                     this.panelContent.arrE.push([this.movei,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
               }
               _loc5_++;
            }
         }
         if(this.haveright == true)
         {
            _loc5_ = 0;
            while(_loc5_ < this.packageDataright.length)
            {
               if(this.typeright == 1)
               {
                  this.mcright = this.mc["rightone"];
                  this.moveiright = "rightone";
               }
               else if(this.typeright == 2)
               {
                  if(this.packageDataright.length == 2)
                  {
                     this.mcright = this.mc["twoboxright"];
                     this.moveiright = "twoboxright";
                  }
                  else if(this.packageDataright.length == 3)
                  {
                     this.mcright = this.mc["threeboxright"];
                     this.moveiright = "threeboxright";
                  }
                  else
                  {
                     this.mcright = this.mc["fourboxright"];
                     this.moveiright = "fourboxright";
                  }
               }
               else if(this.typeright == 3)
               {
                  if(this.packageDataright.length == 2)
                  {
                     this.mcright = this.mc["twoboxupdateright"];
                     this.moveiright = "twoboxupdateright";
                  }
                  else if(this.packageDataright.length == 3)
                  {
                     this.mcright = this.mc["threeboxupdateright"];
                     this.moveiright = "threeboxupdateright";
                  }
                  else
                  {
                     this.mcright = this.mc["fourboxupdateright"];
                     this.moveiright = "fourboxupdateright";
                  }
               }
               _loc2_ = this.packageDataright[_loc5_].id.split("_");
               if(_loc2_[0] == "skill")
               {
                  _loc1_ = Central.main.SKILL_DATA["skill" + _loc2_[1]];
                  Central.main.showIconData(this.mcright["Item_" + _loc5_]["Icon_0"],"skill" + _loc2_[1],"1",true);
               }
               else
               {
                  Central.main.showIconData(this.mcright["Item_" + _loc5_]["Icon_0"],_loc2_[0] + _loc2_[1]);
               }
               _loc3_ = this.packageDataright[_loc5_].cost.split("_");
               trace("tmparray = " + _loc3_);
               if(_loc2_[0] == "skill")
               {
                  this.mcright["Item_" + _loc5_]["skillName"].text = _loc1_.name;
               }
               else
               {
                  this.mcright["Item_" + _loc5_]["skillName"].text = "";
               }
               this.mcright["Item_" + _loc5_]["skill"]["price_1"].text = String(_loc3_[1]);
               this.mcright["Item_" + _loc5_]["skill"]["price_2"].text = String(_loc3_[0]);
               _loc4_ = true;
               if(this.packageDataright.length > 1 && _loc5_ > 0 && this.typeright == 3)
               {
                  trace("bool = " + _loc4_);
                  trace("skill = " + this.packageDataright[_loc5_ - 1 < 0 ? 0 : _loc5_ - 1].id);
                  _loc9_[1] = this.packageDataright[_loc5_ - 1].id;
                  _loc4_ = Boolean(Central.main.getMainChar().hasSkill("skill" + _loc9_[1]));
               }
               this.panelContent.arrA.push([this.moveiright,"Item_" + _loc5_,"skill","free1"],this.isZh ? "普通用戶" : "Free User");
               this.panelContent.arrA.push([this.moveiright,"Item_" + _loc5_,"skill","emb1"],this.isZh ? "高級用戶" : "Emblem");
               this.panelContent.arrB.push([this.moveiright,"Item_" + _loc5_,"skill","buyBtn_1","buyBtn_1"],this.buyPackageright,this.isZh ? "購買" : "Buy",Central.main.account.getAccountBalance() >= _loc3_[1] && _loc4_);
               this.panelContent.arrB.push([this.moveiright,"Item_" + _loc5_,"skill","buyBtn_2","buyBtn_1"],this.buyPackageright,this.isZh ? "購買" : "Buy",Central.main.account.getAccountBalance() >= _loc3_[0] && _loc4_);
               this.panelContent.arrB.push([this.moveiright,"Item_" + _loc5_,"skill","getEmblemBtn"],Central.main.gotoPaymentGateway,this.isZh ? "購買高級" : "Get Emblem",true);
               this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill","buyBtn_1"],!this.isEmblem);
               this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill","buyBtn_2"],this.isEmblem);
               this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill","getEmblemBtn"],!this.isEmblem);
               this.skill_inv = [];
               trace("!(i > this.getNum) = " + (_loc5_ <= this.getNum));
               this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],_loc5_ <= this.getNum);
               this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],_loc5_ > this.getNum);
               if(_loc2_[0] == "skill")
               {
                  this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
               }
               else
               {
                  this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.toolkit.hasItem(_loc2_[0] + _loc2_[1]));
                  this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.toolkit.hasItem(_loc2_[0] + _loc2_[1]));
               }
               if(this.typeright == 3)
               {
                  if(this.packageDataright.length == 2 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataright[1].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]));
                  }
                  else if(this.packageDataright.length == 2 && _loc5_ == 1)
                  {
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc6_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
                  else if(this.packageDataright.length == 3 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataright[1].id;
                     _loc7_[1] = this.packageDataright[2].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                  }
                  else if(this.packageDataright.length == 3 && _loc5_ == 1)
                  {
                     _loc6_[1] = this.packageDataright[0].id;
                     _loc7_[1] = this.packageDataright[2].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                  }
                  else if(this.packageDataright.length == 3 && _loc5_ == 2)
                  {
                     _loc6_[1] = this.packageDataright[0].id;
                     _loc7_[1] = this.packageDataright[1].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc7_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
                  else if(this.packageDataright.length == 4 && _loc5_ == 0)
                  {
                     _loc6_[1] = this.packageDataright[1].id;
                     _loc7_[1] = this.packageDataright[2].id;
                     _loc8_[1] = this.packageDataright[3].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataright.length == 4 && _loc5_ == 1)
                  {
                     _loc6_[1] = this.packageDataright[0].id;
                     _loc7_[1] = this.packageDataright[2].id;
                     _loc8_[1] = this.packageDataright[3].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataright.length == 4 && _loc5_ == 2)
                  {
                     _loc6_[1] = this.packageDataright[0].id;
                     _loc7_[1] = this.packageDataright[1].id;
                     _loc8_[1] = this.packageDataright[3].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) || Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                  }
                  else if(this.packageDataright.length == 4 && _loc5_ == 3)
                  {
                     _loc6_[1] = this.packageDataright[0].id;
                     _loc7_[1] = this.packageDataright[1].id;
                     _loc8_[1] = this.packageDataright[2].id;
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"skill"],!Central.main.getMainChar().hasSkill("skill" + _loc2_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc6_[1]) && !Central.main.getMainChar().hasSkill("skill" + _loc7_[1]) && Central.main.getMainChar().hasSkill("skill" + _loc8_[1]));
                     this.panelContent.arrE.push([this.moveiright,"Item_" + _loc5_,"tick"],Central.main.getMainChar().hasSkill("skill" + _loc2_[1]));
                  }
               }
               _loc5_++;
            }
         }
      }
      
      public function show() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SkillPackageLimit.getPackageStatus",[Central.main.account.getAccountSessionKey()],this.getstatus);
      }
      
      private function getstatus(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            if(param1.result.package_data != null && param1.result.package_type != 9)
            {
               this.typeleft = param1.result.package_type;
               this.packageDataleft = param1.result.package_data;
               this.countdownRemainTimeleft = param1.result.time_limit;
               this.haveleft = true;
               if(this.typeleft == 2)
               {
                  this.packageDataright = param1.result.package_data[1];
                  this.typeright = this.typeleft;
                  this.haveright = true;
               }
            }
            else if(this.typeleft == 9)
            {
               this.haveleft = false;
            }
            if(this.isFirstIn)
            {
               this.gotoAndPlay("show");
               this.isFirstIn = false;
            }
            else
            {
               this.updateCountTimer();
               this.countdownTimeCountingleft.startTimer(null,this.countdownRemainTimeleft,this.RestartCountCounting,this.updateCountCounting,"[time]");
               this.check();
            }
            Central.main.hideAmfLoading();
         }
      }
      
      public function onShow(param1:MovieClip) : void
      {
         Out.debug(this,"onShow");
         this.mc = param1["panel"];
         if(this.haveleft == true)
         {
            this.countdownTimeCountingleft.stopTimer();
            this.updateCountTimer();
            this.countdownTimeCountingleft.startTimer(null,this.countdownRemainTimeleft,this.RestartCountCounting,this.updateCountCounting,"[time]");
         }
         if(this.haveright == true)
         {
            this.countdownTimeCountingright.stopTimer();
            this.updateCountTimerright();
            this.countdownTimeCountingright.startTimer(null,this.countdownRemainTimeright,this.RestartCountCountingright,this.updateCountCountingright,"[time]");
         }
         this.check();
      }
      
      private function check() : void
      {
         this.mc["rightone"].visible = false;
         this.mc["twoboxright"].visible = false;
         this.mc["twoboxupdateright"].visible = false;
         this.mc["threeboxright"].visible = false;
         this.mc["threeboxupdateright"].visible = false;
         this.mc["fourboxright"].visible = false;
         this.mc["fourboxupdateright"].visible = false;
         if(this.haveright != false)
         {
            if(this.typeright == 1)
            {
               this.mc["rightone"].visible = true;
            }
            else if(this.typeright == 2)
            {
               if(this.packageDataright.length == 2)
               {
                  this.mc["twoboxright"].visible = true;
               }
               else if(this.packageDataright.length == 3)
               {
                  this.mc["threeboxright"].visible = true;
               }
               else
               {
                  this.mc["fourboxright"].visible = true;
               }
            }
            else if(this.typeright == 3)
            {
               if(this.packageDataright.length == 2)
               {
                  this.mc["twoboxupdateright"].visible = true;
               }
               else if(this.packageDataright.length == 3)
               {
                  this.mc["threeboxupdateright"].visible = true;
               }
               else
               {
                  this.mc["fourboxupdateright"].visible = true;
               }
            }
         }
         this.mc["leftone"].visible = false;
         this.mc["twoboxleft"].visible = false;
         this.mc["twoboxupdateleft"].visible = false;
         this.mc["threeboxleft"].visible = false;
         this.mc["threeboxupdateleft"].visible = false;
         this.mc["fourboxleft"].visible = false;
         this.mc["fourboxupdateleft"].visible = false;
         if(this.haveleft == true)
         {
            if(this.typeleft == 1)
            {
               this.mc["leftone"].visible = true;
            }
            else if(this.typeleft == 2)
            {
               if(this.packageDataleft.length == 2)
               {
                  this.mc["twoboxleft"].visible = true;
               }
               else if(this.packageDataleft.length == 3)
               {
                  this.mc["threeboxleft"].visible = true;
               }
               else
               {
                  this.mc["fourboxleft"].visible = true;
               }
            }
            else if(this.typeleft == 3)
            {
               if(this.packageDataleft.length == 2)
               {
                  this.mc["twoboxupdateleft"].visible = true;
               }
               else if(this.packageDataleft.length == 3)
               {
                  this.mc["threeboxupdateleft"].visible = true;
               }
               else
               {
                  this.mc["fourboxupdateleft"].visible = true;
               }
            }
         }
         this.display();
      }
      
      private function display() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         if(this.haveleft == true)
         {
            _loc2_ = this.packageDataleft[0].cost.split("_");
            this.discountTxt = (_loc2_[1] - _loc2_[0]) / _loc2_[1] * 100;
            _loc1_ = this.isZh ? "忍者紋章可享有[amount]%優惠" : "Emblem User privilege [amount]% OFF";
            _loc1_ = _loc1_.replace("[amount]",this.discountTxt);
            this.mc["emblemleftTxt"].text = _loc1_;
         }
         else
         {
            this.mc["leftred"].visible = false;
            this.mc["emblemBtnleft"].visible = false;
            this.mc["emblemleftTxt"].visible = false;
            this.mc["leftblock"].visible = false;
            this.mc["leftcloud"].visible = false;
            this.mc["leftwatchMc"].visible = false;
            this.mc["leftrightcoud"].visible = false;
            this.mc["lefleftblock"].visible = false;
            this.mc["leftmidblock"].visible = false;
            this.mc["leftrightblock"].visible = false;
            this.mc["leftback"].visible = false;
            this.mc["man"].visible = false;
            this.mc["leftdayTxt"].visible = false;
            this.mc["lefthourTxt"].visible = false;
            this.mc["leftminTxt"].visible = false;
            this.mc["leftdayNameTxt"].visible = false;
            this.mc["lefthourNameTxt"].visible = false;
            this.mc["leftminNameTxt"].visible = false;
         }
         if(this.haveright == true)
         {
            _loc2_ = this.packageDataright[0].cost.split("_");
            this.discountTxt = (_loc2_[1] - _loc2_[0]) / _loc2_[1] * 100;
            _loc1_ = this.isZh ? "忍者紋章可享有[amount]%優惠" : "Emblem User privilege [amount]% OFF";
            _loc1_ = _loc1_.replace("[amount]",this.discountTxt);
            this.mc["emblemrightTxt"].text = _loc1_;
         }
         else
         {
            this.mc["emblemrightTxt"].visible = false;
            this.mc["emblemBtnright"].visible = false;
            this.mc["rightred"].visible = false;
            this.mc["rightbord"].visible = false;
            this.mc["rightcordd"].visible = false;
            this.mc["rightwatchMc"].visible = false;
            this.mc["rightcourd"].visible = false;
            this.mc["rightdayTxt"].visible = false;
            this.mc["rightdayNameTxt"].visible = false;
            this.mc["righthourTxt"].visible = false;
            this.mc["righthourNameTxt"].visible = false;
            this.mc["rightminTxt"].visible = false;
            this.mc["rightminNameTxt"].visible = false;
            this.mc["rightrightmood"].visible = false;
            this.mc["rightmidmood"].visible = false;
            this.mc["rightleftmod"].visible = false;
            this.mc["rackback"].visible = false;
         }
         if(this.haveleft == false)
         {
            this.mc["notopen"].visible = true;
         }
         else
         {
            this.mc["notopen"].visible = false;
         }
         this.loadPanelContent();
      }
      
      private function buyPackage(param1:MouseEvent) : void
      {
         var tmparray:Array = null;
         var token:int = 0;
         var evt:MouseEvent = param1;
         this.buyType = int(evt.currentTarget.parent.parent.parent.name.replace("Item_",""));
         trace("test type = " + this.buyType);
         tmparray = this.packageDataleft[this.buyType].cost.split("_");
         token = Account.getAccountType() == Account.PREMIUM ? int(tmparray[0]) : int(tmparray[1]);
         this.packageIdForBuy = this.packageDataleft[this.buyType].id;
         if(this.buyType != 0 && this.typeleft == 3)
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + token + "個藍幣升級嗎?" : "Are you sure to buy by using " + token + " Token(s)?",this.confirmBuyPackage,function():*
            {
            });
         }
         else
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + token + "個藍幣購買嗎?" : "Are you sure to buy by using " + token + " Token(s)?",this.confirmBuyPackage,function():*
            {
            });
         }
      }
      
      private function buyPackageright(param1:MouseEvent) : void
      {
         var tmparray:Array = null;
         var token:int = 0;
         var evt:MouseEvent = param1;
         this.buyType = int(evt.currentTarget.parent.parent.parent.name.replace("Item_",""));
         trace("test type = " + this.buyType);
         tmparray = this.packageDataright[this.buyType].cost.split("_");
         token = Account.getAccountType() == Account.PREMIUM ? int(tmparray[0]) : int(tmparray[1]);
         this.packageIdForBuy = this.packageDataright[this.buyType].id;
         if(this.buyType != 0 && this.typeright == 3)
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + token + "個藍幣升級嗎?" : "Are you sure to buy by using " + token + " Token(s)?",this.confirmBuyPackageright,function():*
            {
            });
         }
         else
         {
            Central.main.showConfirmation(this.isZh ? "要使用" + token + "個藍幣購買嗎?" : "Are you sure to buy by using " + token + " Token(s)?",this.confirmBuyPackageright,function():*
            {
            });
         }
      }
      
      private function confirmBuyPackage() : void
      {
         if(this.packageDataleft[this.buyType].id != this.packageIdForBuy)
         {
            if(AppData.lang == AppData.ZH)
            {
               Central.main.showOk("傳奇忍術套裝已經刷新了, 請重新載入頁面。");
            }
            else
            {
               Central.main.showOk("Legendary Skill Package have been refresh, please reload the page.");
            }
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SkillPackageLimit.buySkillLimit",[Account.getAccountSessionKey(),this.packageDataleft[this.buyType].id],this.getBuyPackage);
      }
      
      private function confirmBuyPackageright() : void
      {
         if(this.packageDataright[this.buyType].id != this.packageIdForBuy)
         {
            if(AppData.lang == AppData.ZH)
            {
               Central.main.showOk("傳奇忍術套裝已經刷新了, 請重新載入頁面。");
            }
            else
            {
               Central.main.showOk("Legendary Skill Package have been refresh, please reload the page.");
            }
            return;
         }
         Central.main.showAmfLoading();
         Central.main.amfClient.service("SkillPackageLimit.buyLimitPackage",[Account.getAccountSessionKey(),this.packageDataright[this.buyType].id],this.getBuyPackage);
      }
      
      private function getBuyPackage(param1:Object) : void
      {
         if(Central.main.validateAmfResponse(param1))
         {
            Account.balance = Account.getAccountBalance() - param1.cost;
            Central.main.showInfo(this.isZh ? "購買成功" : "Buy Successful.");
            this.show();
            Central.main.hideAmfLoading();
         }
      }
      
      private function hide(param1:MouseEvent = null) : void
      {
         this.countdownTimeCountingleft.stopTimer();
         if(this.haveright == true)
         {
            this.countdownTimeCountingright.stopTimer();
         }
         this.gotoAndPlay(Timeline.EXIT);
      }
      
      private function updateCountCounting() : void
      {
         --this.countdownRemainTimeleft;
         this.updateCountTimer();
      }
      
      private function updateCountCountingright() : void
      {
         --this.countdownRemainTimeright;
         this.updateCountTimerright();
      }
      
      private function RestartCountCounting() : void
      {
         if(this.countdownRemainTimeleft > 0)
         {
            this.countdownTimeCountingleft.startTimer(null,this.countdownRemainTimeleft,this.RestartCountCounting,this.updateCountCounting,"[time]");
         }
         else
         {
            this.countdownTimeCountingleft.stopTimer();
            this.countdownTimeleft[0] = "-";
            this.countdownTimeleft[1] = "-";
            this.countdownTimeleft[2] = "-";
            this.show();
         }
         this.updatePanel();
      }
      
      private function RestartCountCountingright() : void
      {
         if(this.countdownRemainTimeright > 0)
         {
            this.countdownTimeCountingright.startTimer(null,this.countdownRemainTimeright,this.RestartCountCountingright,this.updateCountCountingright,"[time]");
         }
         else
         {
            this.countdownTimeCountingright.stopTimer();
            this.countdownTimeright[0] = "-";
            this.countdownTimeright[1] = "-";
            this.countdownTimeright[2] = "-";
            this.show();
         }
         this.updatePanel();
      }
      
      private function updateCountTimer() : void
      {
         var _loc1_:Object = this.convertTimeToDate(this.countdownRemainTimeleft);
         this.countdownTimeleft = [];
         this.countdownTimeleft.push(_loc1_.day);
         this.countdownTimeleft.push(this.convertToDigit(_loc1_.hour,2));
         this.countdownTimeleft.push(this.convertToDigit(_loc1_.minute,2));
         this.countdownTimeleft.push(this.convertToDigit(_loc1_.second,2));
         this.mc["leftdayTxt"].text = this.countdownTimeleft[0] > 0 ? String(this.countdownTimeleft[0]) : String(this.countdownTimeleft[1]);
         this.mc["lefthourTxt"].text = this.countdownTimeleft[0] > 0 ? String(this.countdownTimeleft[1]) : String(this.countdownTimeleft[2]);
         this.mc["leftminTxt"].text = this.countdownTimeleft[0] > 0 ? String(this.countdownTimeleft[2]) : String(this.countdownTimeleft[3]);
         this.mc["leftdayNameTxt"].text = this.countdownTimeleft[0] > 0 ? "D" : "H";
         this.mc["lefthourNameTxt"].text = this.countdownTimeleft[0] > 0 ? "H" : "M";
         this.mc["leftminNameTxt"].text = this.countdownTimeleft[0] > 0 ? "M" : "S";
      }
      
      private function updateCountTimerright() : void
      {
         var _loc1_:Object = this.convertTimeToDate(this.countdownRemainTimeright);
         this.countdownTimeright = [];
         this.countdownTimeright.push(_loc1_.day);
         this.countdownTimeright.push(this.convertToDigit(_loc1_.hour,2));
         this.countdownTimeright.push(this.convertToDigit(_loc1_.minute,2));
         this.countdownTimeright.push(this.convertToDigit(_loc1_.second,2));
         this.mc["rightdayTxt"].text = this.countdownTimeright[0] > 0 ? String(this.countdownTimeright[0]) : String(this.countdownTimeright[1]);
         this.mc["righthourTxt"].text = this.countdownTimeright[0] > 0 ? String(this.countdownTimeright[1]) : String(this.countdownTimeright[2]);
         this.mc["rightminTxt"].text = this.countdownTimeright[0] > 0 ? String(this.countdownTimeright[2]) : String(this.countdownTimeright[3]);
         this.mc["rightdayNameTxt"].text = this.countdownTimeright[0] > 0 ? "D" : "H";
         this.mc["righthourNameTxt"].text = this.countdownTimeright[0] > 0 ? "H" : "M";
         this.mc["rightminNameTxt"].text = this.countdownTimeright[0] > 0 ? "M" : "S";
      }
      
      private function convertTimeToDate(param1:int) : Object
      {
         var _loc2_:int = Math.floor(param1 / (60 * 60 * 24));
         param1 -= _loc2_ * 60 * 60 * 24;
         var _loc3_:int = Math.floor(param1 / (60 * 60));
         param1 -= _loc3_ * 60 * 60;
         var _loc4_:int = Math.floor(param1 / 60);
         param1 -= _loc4_ * 60;
         var _loc5_:Object = {};
         _loc5_.day = _loc2_;
         _loc5_.hour = _loc3_;
         _loc5_.minute = _loc4_;
         _loc5_.second = param1;
         return _loc5_;
      }
      
      private function convertToDigit(param1:String, param2:int) : String
      {
         if(param1 == null)
         {
            param1 = "";
         }
         while(param1.length < param2)
         {
            param1 = "0" + param1;
         }
         return param1;
      }
      
      private function updatePanel() : void
      {
         super.loadPanelContent();
      }
      
      internal function frame1() : *
      {
         this.stop();
      }
      
      internal function frame9() : *
      {
         this.onShow(this);
      }
      
      internal function frame18() : *
      {
         this.stop();
      }
      
      internal function frame32() : *
      {
         this.gotoAndStop("idle");
      }
   }
}

import flash.display.MovieClip;
import flash.events.TimerEvent;
import flash.utils.Timer;

class EnergyRefillSystem
{
   
   private var energyTimer:Timer = null;
   
   private var slotHolder:MovieClip;
   
   private var energyTime:uint;
   
   private var remainingTime:int;
   
   private var cbFnComplete:Function;
   
   private var cbFnUpdate:Function;
   
   private var desText:String;
   
   public function EnergyRefillSystem()
   {
      super();
   }
   
   public function startTimer(param1:MovieClip, param2:int, param3:Function, param4:Function, param5:String) : *
   {
      var _loc6_:int = 0;
      var _loc7_:int = 0;
      var _loc8_:String = null;
      this.slotHolder = param1;
      this.remainingTime = param2;
      this.cbFnComplete = param3;
      this.cbFnUpdate = param4;
      this.desText = param5;
      if(this.remainingTime == 0)
      {
         this.cbFnComplete();
         return;
      }
      if(this.energyTimer == null)
      {
         if(this.slotHolder)
         {
            this.slotHolder["timeTxt"].visible = true;
         }
         _loc6_ = int(this.remainingTime);
         if(_loc6_ < 0)
         {
            _loc6_ = 0;
         }
         _loc7_ = Math.floor(_loc6_ / 60);
         _loc6_ %= 60;
         _loc7_ %= 60;
         _loc8_ = String(this.checkDigits(_loc7_) + ":" + this.checkDigits(_loc6_));
         if(this.slotHolder)
         {
            this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc8_);
         }
         this.energyTimer = new Timer(1000,this.remainingTime);
         this.energyTimer.addEventListener(TimerEvent.TIMER,this.onUpdateProgress);
         this.energyTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onTimerComplete);
         this.energyTimer.start();
      }
   }
   
   private function onUpdateProgress(param1:TimerEvent) : void
   {
      var _loc2_:int = 0;
      var _loc3_:int = 0;
      var _loc4_:String = null;
      if(this.remainingTime > 0)
      {
         this.cbFnUpdate();
         --this.remainingTime;
      }
      if(Boolean(this.slotHolder) && Boolean(this.slotHolder["timeTxt"]))
      {
         _loc2_ = int(this.remainingTime);
         if(_loc2_ < 0)
         {
            _loc2_ = 0;
         }
         _loc3_ = Math.floor(_loc2_ / 60);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc4_ = String(this.checkDigits(_loc3_) + ":" + this.checkDigits(_loc2_));
         if(this.slotHolder)
         {
            this.slotHolder["timeTxt"].text = this.desText.replace("[time]",_loc4_);
         }
      }
   }
   
   private function onTimerComplete(param1:TimerEvent) : void
   {
      if(this.cbFnComplete != null)
      {
         this.stopTimer();
         this.cbFnComplete();
      }
   }
   
   public function stopTimer() : *
   {
      if(this.energyTimer != null)
      {
         this.energyTimer.reset();
         this.energyTimer.stop();
         this.energyTimer = null;
      }
   }
   
   private function checkDigits(param1:int) : String
   {
      if(param1.toString().length < 2)
      {
         return "0" + param1.toString();
      }
      return param1.toString();
   }
}
