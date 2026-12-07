package ninjasaga.base
{
   import com.utils.GF;
   import com.utils.Mixer;
   import com.utils.Out;
   import flash.display.MovieClip;
   import flash.geom.Point;
   import gs.TweenLite;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.Data;
   import ninjasaga.data.PositionType;
   
   public class SkillBase extends ExtendedMovieClip
   {
      
      protected var _skillId:String;
      
      protected var actionFinish_CB:Function = null;
      
      protected var attackHit_CB:Function = null;
      
      protected var finalMeleePoint:Point;
      
      protected var foPoint:Point;
      
      protected var foStartPoint:Point;
      
      protected var foTargetPoint:Point;
      
      protected var sndArr:Array = new Array();
      
      protected var _isPlaySpecialEffect:Boolean = true;
      
      public function SkillBase()
      {
         super();
      }
      
      public function set skillId(param1:String) : void
      {
         this._skillId = param1;
      }
      
      public function setupFace(param1:Item) : void
      {
         var faceMc:MovieClip = null;
         var _item:Item = param1;
         try
         {
            faceMc = this["head"]["face"];
            GF.removeAllChild(faceMc);
            try
            {
            }
            catch(e:Error)
            {
               Out.error(this,"[face] linkage not found. :: " + e.message);
            }
         }
         catch(e:Error)
         {
            Out.error(this,"[face] MovieClip not found. :: " + e.message);
         }
      }
      
      public function setupHair(param1:Item, param2:Boolean = false) : void
      {
         var backHairMc:MovieClip;
         var hairMc:MovieClip = null;
         var backHair:MovieClip = null;
         var _item:Item = param1;
         var hasBackHair:Boolean = param2;
         try
         {
            hairMc = this["head"]["hair"];
            GF.removeAllChild(hairMc);
            try
            {
               hairMc.addChild(_item.getAsset("hair"));
            }
            catch(e:Error)
            {
               Out.error(this,"[hair] linkage not found. :: " + e.message);
            }
         }
         catch(e:Error)
         {
            Out.error(this,"[hair] MovieClip not found. :: " + e.message);
         }
         backHairMc = this["back_hair"];
         GF.removeAllChild(backHairMc);
         if(hasBackHair)
         {
            try
            {
               try
               {
                  backHair = _item.getAsset("back_hair");
                  if(backHair != null)
                  {
                     backHairMc.addChild(backHair);
                  }
               }
               catch(e:Error)
               {
                  Out.error(this,"[back_hair] linkage not found. :: " + e.message);
               }
            }
            catch(e:Error)
            {
               Out.error(this,"[back_hair] MovieClip not found. :: " + e.message);
            }
         }
      }
      
      public function setupBodyPart(param1:Item, param2:Boolean = false) : void
      {
         var bodyPartArr:Array = null;
         var i:uint = 0;
         var itemMc:MovieClip = null;
         var skirt:MovieClip = null;
         var _item:Item = param1;
         var _setupSkirt:Boolean = param2;
         bodyPartArr = Data.getBodyPartArr();
         i = 0;
         while(i < bodyPartArr.length)
         {
            try
            {
               itemMc = _item.getAsset(bodyPartArr[i]);
            }
            catch(e:Error)
            {
               Out.error(this,"[" + bodyPartArr[i] + "] linkage not found. :: " + e.message);
            }
            try
            {
               GF.removeAllChild(this[bodyPartArr[i]]);
               this[bodyPartArr[i]].addChild(itemMc);
            }
            catch(e:Error)
            {
               Out.error(this,"[" + bodyPartArr[i] + "] MovieClip not found. :: " + e.message);
            }
            i++;
         }
         try
         {
            GF.removeAllChild(this["skirt"]);
         }
         catch(e:Error)
         {
            Out.error(this,"[skirt] cannot remove child :: " + e.message);
         }
         if(_setupSkirt)
         {
            try
            {
               skirt = _item.getAsset("skirt");
            }
            catch(e:Error)
            {
               Out.error(this,"[skirt] linkage not found. :: " + e.message);
            }
            try
            {
               this["skirt"].addChild(skirt);
            }
            catch(e:Error)
            {
               Out.error(this,"[skirt] MovieClip not found. :: " + e.message);
            }
         }
      }
      
      public function setupWeapon(param1:Item) : void
      {
         var weaponMc:MovieClip = null;
         var _item:Item = param1;
         try
         {
            weaponMc = this["weapon"];
            GF.removeAllChild(weaponMc);
            try
            {
               weaponMc.addChild(_item.getAsset("weapon"));
            }
            catch(e:Error)
            {
               Out.error(this,"[weapon] linkage not found. :: " + e.message);
            }
         }
         catch(e:Error)
         {
            Out.error(this,"[weapon] MovieClip not found. :: " + e.message);
         }
      }
      
      public function setupBackItem(param1:Item) : void
      {
         var _item:Item = param1;
         try
         {
            this.UnSetupBackItem();
            try
            {
               MovieClip(this["back"]).addChild(_item.getAsset("back_item"));
            }
            catch(e:Error)
            {
               Out.error(this,"[back] linkage not found. :: " + e.message);
            }
         }
         catch(e:Error)
         {
            Out.error(this,"[back] MovieClip not found. :: " + e.message);
         }
      }
      
      public function UnSetupBackItem() : void
      {
         try
         {
            GF.removeAllChild(MovieClip(this["back"]));
         }
         catch(e:Error)
         {
            Out.error(this,"[back] MovieClip not found. :: " + e.message);
         }
      }
      
      public function changeHairColor(param1:Array, param2:Boolean = false) : void
      {
         var _hairColor:Array = param1;
         var hasBackHair:Boolean = param2;
         try
         {
            GF.changeColor(this["head"]["hair"].getChildAt(0)["hair_color_1"],_hairColor[0]);
            GF.changeColor(this["head"]["hair"].getChildAt(0)["hair_color_2"],_hairColor[1]);
            if(hasBackHair)
            {
               if(this["back_hair"].numChildren > 0)
               {
                  GF.changeColor(this["back_hair"].getChildAt(0)["hair_color_1"],_hairColor[0]);
                  GF.changeColor(this["back_hair"].getChildAt(0)["hair_color_2"],_hairColor[1]);
               }
            }
         }
         catch(e:Error)
         {
            Out.error(this,"Failed to change hair color. :: " + e.message);
         }
      }
      
      public function changeSkinColor(param1:Number) : void
      {
         var bodyPartArr:Array = null;
         var i:uint = 0;
         var _skinColor:Number = param1;
         try
         {
            GF.changeColor(this["head"]["face"].getChildAt(0)["skin_color"],_skinColor);
         }
         catch(e:Error)
         {
            Out.error(this,"Failed to change face skin color. :: " + e.message);
         }
         bodyPartArr = Data.getBodyPartArr();
         i = 0;
         while(i < bodyPartArr.length)
         {
            try
            {
               GF.changeColor(this[bodyPartArr[i]].getChildAt(0)["skin_color"],_skinColor);
            }
            catch(e:Error)
            {
               if(bodyPartArr[i] != "lower_body")
               {
                  Out.error(this,"Failed to change " + bodyPartArr[i] + " color. :: " + e.message);
               }
            }
            i++;
         }
      }
      
      public function initShandowCharacter(param1:String, param2:MovieClip = null) : void
      {
         var _loc4_:* = undefined;
         if(param2 == null)
         {
            param2 = this;
         }
         var _loc3_:MovieClip = param2[param1];
         if(!Central.battle.getAttacker())
         {
            _loc4_ = Central.main.getMainChar();
         }
         else
         {
            _loc4_ = Central.battle.getAttacker();
         }
         Central.main.graphicController.setupFace(_loc3_,_loc4_.getFace(),_loc4_.getSkinColor());
         _loc4_.cloneHead(_loc3_["head"]);
         Central.main.graphicController.setupBodySet(_loc3_,_loc4_.getBodySet(),_loc4_.getGender(),_loc4_.getSkinColor());
         if(_loc4_.getBackItem())
         {
            Central.main.graphicController.setupBackItem(_loc3_,_loc4_.getBackItem());
         }
      }
      
      public function set isPlaySpecialEffect(param1:Boolean) : void
      {
         this._isPlaySpecialEffect = param1;
      }
      
      public function playSpecialEffect() : void
      {
         var _loc1_:* = undefined;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         Out.debug(this,"playSpecialEffect");
         if(this._isPlaySpecialEffect)
         {
            _loc1_ = Central.battle.getAttacker();
            if(_loc1_ != null)
            {
               _loc2_ = Central.skill.getSpecialEffect(this._skillId);
               _loc3_ = _loc1_.getStaticFullBody();
               _loc3_.scaleX *= -Data.SKILL_CLOSEUP_SCALE;
               _loc3_.scaleY *= Data.SKILL_CLOSEUP_SCALE;
               _loc3_.x += _loc3_.width;
               _loc2_["tweenMc"]["holder"].addChild(_loc3_);
               Central.battle.addSpecialEffect(_loc2_);
            }
         }
      }
      
      protected function onAttackHit() : void
      {
         if(this.attackHit_CB != null)
         {
            this.attackHit_CB();
         }
      }
      
      protected function onActionFinish() : void
      {
         this.stop();
         if(this.actionFinish_CB != null)
         {
            this.actionFinish_CB();
         }
      }
      
      public function setActionFinishCB(param1:Function) : void
      {
         this.actionFinish_CB = param1;
      }
      
      public function setAttackHitCB(param1:Function) : void
      {
         this.attackHit_CB = param1;
      }
      
      protected function playEffect() : void
      {
         var _loc1_:Point = this.globalToLocal(new Point(0,0));
         this["effectMc"].x = _loc1_.x;
         this["effectMc"].y = _loc1_.y;
         this["effectMc"].gotoAndPlay(2);
      }
      
      protected function playFlyingObject(param1:MovieClip) : void
      {
         var _loc2_:Point = null;
         var _loc3_:Point = null;
         var _loc4_:Point = null;
         if(this.foStartPoint != null)
         {
            _loc2_ = this.globalToLocal(this.foStartPoint);
            param1.x = _loc2_.x;
            param1.y = _loc2_.y;
         }
         if(this.foTargetPoint != null)
         {
            _loc3_ = this.globalToLocal(this.foTargetPoint);
            param1.x = _loc3_.x;
            param1.y = _loc3_.y;
         }
         param1.gotoAndPlay(2);
         if(this.foPoint != null)
         {
            _loc4_ = this.globalToLocal(this.foPoint);
            TweenLite.to(param1,param1.totalFrames / Data.FRAME_RATE,{
               "x":_loc4_.x,
               "y":_loc4_.y
            });
         }
      }
      
      public function playAnimation(param1:Object, param2:Point) : void
      {
         if(param1.posType == PositionType.RANGE_1)
         {
            this.foPoint = param2;
         }
         if(param1.posType == PositionType.RANGE_2)
         {
            this.foStartPoint = param2;
         }
         if(param1.posType == PositionType.RANGE_3)
         {
            this.foTargetPoint = param2;
         }
         this.gotoAndPlay(2);
      }
      
      protected function playSound(param1:uint) : void
      {
         if(param1 <= this.sndArr.length - 1)
         {
            Mixer.getInstance().playSound(sndArr[param1]);
         }
      }
   }
}

