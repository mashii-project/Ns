package ninjasaga.data
{
   public final class AppData
   {
      
      private static var applicationType:String;
      
      private static var applicationLanguage:String;
      
      public static var dataVer:String;
      
      public static const FB:String = "facebook";
      
      public static const OK:String = "orkut";
      
      public static const MP:String = "myspace";
      
      public static const YM:String = "minik";
      
      public static const RR:String = "renren";
      
      public static const EN:String = "en";
      
      public static const ZH:String = "zh";
      
      public static const ES:String = "es";
      
      public static const DE:String = "de";
      
      public static const CN:String = "cn";
      
      public static const PT:String = "pt";
      
      public static const SUPPORTED_LANGUAGE:Array = [EN,ZH,ES,DE,CN,PT];
      
      public function AppData()
      {
         super();
      }
      
      public static function set type(param1:String) : void
      {
         applicationType = param1;
      }
      
      public static function get type() : String
      {
         return applicationType;
      }
      
      public static function set lang(param1:String) : void
      {
         applicationLanguage = param1;
      }
      
      public static function get lang() : String
      {
         return applicationLanguage;
      }
      
      public static function get connectorPath() : String
      {
         switch(AppData.type)
         {
            case AppData.YM:
               return "swf/sns/minik_connector.swf";
            default:
               return null;
         }
      }
   }
}

