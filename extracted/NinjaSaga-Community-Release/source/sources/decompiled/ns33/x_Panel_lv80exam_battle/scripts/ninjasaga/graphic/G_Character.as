package ninjasaga.graphic
{
   import com.utils.GF;
   import com.utils.Out;
   import flash.display.MovieClip;
   import ninjasaga.Asset;
   
   public class G_Character implements GI_Character
   {
      
      private var asset:Asset;
      
      private const BODY_PART_ARRAY:* = ["upper_body","lower_body","left_upper_arm","left_lower_arm","left_hand","left_upper_leg","left_lower_leg","left_shoe","right_upper_arm","right_lower_arm","right_hand","right_upper_leg","right_lower_leg","right_shoe"];
      
      public function G_Character()
      {
         super();
         this.asset = Asset.getInstance();
      }
      
      public function setupFace(param1:MovieClip, param2:String, param3:Number) : void
      {
         var mc:MovieClip = null;
         var faceId:String = null;
         var faceMc:MovieClip = null;
         var face:* = undefined;
         mc = param1;
         faceId = param2;
         var skinColor:Number = param3;
         try
         {
            faceMc = mc["head"]["face"];
            if(faceMc.numChildren > 0)
            {
               face = faceMc.getChildAt(0);
               if(face != null)
               {
                  if(faceId == face.faceId)
                  {
                     face.setColor(skinColor);
                     return;
                  }
               }
            }
         }
         catch(e:Error)
         {
            Out.error(this,"setupFace :: 1 :: " + mc + " :: " + faceId + " :: " + e.getStackTrace());
         }
         try
         {
            GF.removeAllChild(faceMc);
            faceMc.addChild(this.asset.getFace(faceId,skinColor));
         }
         catch(e:Error)
         {
            Out.error(this,"setupFace :: 2 :: " + mc + " :: " + faceId + " :: " + e.getStackTrace());
         }
      }
      
      public function setFaceColor(param1:MovieClip, param2:Number) : void
      {
         var mc:MovieClip = null;
         var skinColor:Number = NaN;
         var faceMc:MovieClip = null;
         mc = param1;
         skinColor = param2;
         try
         {
            faceMc = mc["head"]["face"].getChildAt(0).setColor(skinColor);
         }
         catch(e:Error)
         {
            Out.error(this,"setFaceColor :: " + mc + " :: " + skinColor + " :: " + e.getStackTrace());
         }
      }
      
      public function setupBodySet(param1:MovieClip, param2:String, param3:int, param4:Number) : void
      {
         var mc:MovieClip = null;
         var setId:String = null;
         var skinColor:Number = NaN;
         var bodyPartArr:Array = null;
         var i:uint = 0;
         mc = param1;
         setId = param2;
         var gender:int = param3;
         skinColor = param4;
         try
         {
            bodyPartArr = this.BODY_PART_ARRAY;
            i = 0;
            while(i < bodyPartArr.length)
            {
               GF.removeAllChild(mc[bodyPartArr[i]]);
               mc[bodyPartArr[i]].addChild(this.asset.getBodyPart(setId,gender,bodyPartArr[i],skinColor));
               i++;
            }
            if(gender == 1)
            {
               GF.removeAllChild(mc["skirt"]);
               mc["skirt"].addChild(this.asset.getBodyPart(setId,gender,"skirt",skinColor));
            }
         }
         catch(e:Error)
         {
            Out.error(this,"setupBodySet :: " + mc + " :: " + setId + " :: " + skinColor + " :: " + e.getStackTrace());
         }
      }
      
      public function setBodySetColor(param1:MovieClip, param2:Number) : void
      {
         var _loc3_:Array = this.BODY_PART_ARRAY;
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_.length)
         {
            param1[_loc3_[_loc4_]].getChildAt(0).setColor(param2);
            _loc4_++;
         }
      }
      
      public function setupWeapon(param1:MovieClip, param2:String) : void
      {
         var mc:MovieClip = null;
         var wpnId:String = null;
         mc = param1;
         wpnId = param2;
         try
         {
            GF.removeAllChild(mc["weapon"]);
            mc["weapon"].addChild(this.asset.getWeaponGraphic(wpnId));
         }
         catch(e:Error)
         {
            Out.error(this,"setupWeapon :: " + mc + " :: " + wpnId + " :: " + e.getStackTrace());
         }
      }
      
      public function setupBackItem(param1:MovieClip, param2:String) : void
      {
         var mc:MovieClip = null;
         var backId:String = null;
         mc = param1;
         backId = param2;
         try
         {
            GF.removeAllChild(mc["back"]);
            mc["back"].addChild(this.asset.getBackItemGraphic(backId));
         }
         catch(e:Error)
         {
            Out.error(this,"setupBackItem :: " + mc + " :: " + backId + " :: " + e.getStackTrace());
         }
      }
      
      public function unSetupBackitem(param1:MovieClip) : void
      {
         var mc:MovieClip = null;
         mc = param1;
         try
         {
            GF.removeAllChild(mc["back"]);
         }
         catch(e:Error)
         {
            Out.error(this,"unSetupBackitem :: " + mc + " :: " + e.getStackTrace());
         }
      }
   }
}

import flash.display.MovieClip;

interface GI_Character
{
   
   function setupFace(param1:MovieClip, param2:String, param3:Number) : void;
}
