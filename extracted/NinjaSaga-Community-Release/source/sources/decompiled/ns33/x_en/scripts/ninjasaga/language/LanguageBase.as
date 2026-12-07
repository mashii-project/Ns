package ninjasaga.language
{
   import flash.display.MovieClip;
   
   public class LanguageBase extends MovieClip
   {
      
      protected var data:Array = [];
      
      protected var buttonText:Object = {};
      
      protected var titleText:Object = {};
      
      protected var petText:Object = {};
      
      protected var enemyText:Object = {};
      
      protected var NPCText:Object = {};
      
      protected var FeedText:Object = {};
      
      protected var effectText:Object = {};
      
      protected var gearsetText:Object = {};
      
      protected var extraEffectText:Object = {};
      
      protected var dataArr:Array = [];
      
      public function LanguageBase()
      {
         super();
      }
      
      public function get(param1:int) : *
      {
         return this.data[param1];
      }
      
      public function btnTxt(param1:String) : String
      {
         return this.buttonText[param1];
      }
      
      public function titleTxt(param1:String) : String
      {
         return this.titleText[param1];
      }
      
      public function petDataTxt(param1:int) : String
      {
         return this.petText[param1];
      }
      
      public function enemyDataTxt(param1:String) : *
      {
         return this.enemyText[param1];
      }
      
      public function NPCDataTxt(param1:String) : String
      {
         return this.NPCText[param1];
      }
      
      public function FeedDataText(param1:String) : *
      {
         return this.FeedText[param1];
      }
      
      public function effectDataTxt(param1:String) : String
      {
         return this.effectText[param1];
      }
      
      public function getGearsetText(param1:String) : String
      {
         return this.gearsetText[param1];
      }
      
      public function getExtraEffectText(param1:String) : String
      {
         return this.extraEffectText[param1];
      }
      
      public function getData() : Array
      {
         return this.data;
      }
      
      public function getButtonText() : Object
      {
         return this.buttonText;
      }
      
      public function getTitleText() : Object
      {
         return this.titleText;
      }
      
      public function getPetText() : Object
      {
         return this.petText;
      }
      
      public function getEnemyText() : Object
      {
         return this.enemyText;
      }
      
      public function getNPCText() : Object
      {
         return this.NPCText;
      }
      
      public function getFeedText() : Object
      {
         return this.FeedText;
      }
      
      public function getEffectText() : Object
      {
         return this.effectText;
      }
   }
}

