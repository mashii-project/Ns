package ninjasaga
{
   import flash.utils.ByteArray;
   import flash.utils.Endian;

   public class Central
   {
      
      private static var _main:*;
      
      private static var _battle:*;
      
      private static var _skill:*;
      
      private static var _panel:*;
      
      private static var _mission:*;
      
      private static var _map:*;
      
      private static var _token:*;
      
      private static var _sns:*;
      
      private static var _clan:*;
      
      private static var _socket:*;
      
      private static var _client:*;
      
      public function Central()
      {
         super();
      }
      
      public static function set main(param1:*) : void
      {
         _main = param1;
         installCompat(param1); // GENJUTSU
      }
      
      // GENJUTSU (ninja_saga.swf defines Central, so the patch lives here): panels taken from newer client builds call Main functions the 3.3
      // code library does not have. They are added to the (dynamic) Main class object
      // here, with 3.3 behaviour: no skill profiles, no client-side anti-bot data.
      private static function installCompat(m:*) : void
      {
         var same:Function = null;
         if(m == null)
         {
            return;
         }
         same = function(param1:*, param2:* = null):*
         {
            return param1 == null ? "" : param1;
         };
         // 2018 World Cup popup: its panel is not in this build, and it would open on every login.
         m["ninecup"] = false;
         m["applyProfileToParty"] = function(param1:String, param2:Function = null):void
         {
            var party:Array = m.partyMembers;
            if(party == null || party.length == 0)
            {
               if(param2 != null)
               {
                  param2();
               }
               return;
            }
            m.loadCharacterSwf(party,param2);
         };
         m["applyProfileFromRaw"] = function(param1:*, param2:Object, param3:String):void
         {
         };
         m["getDisplayData"] = function(param1:String, param2:Object = null):Object
         {
            return m.toolkit.getDisplayData(param1,param2);
         };
         m["gk"] = function(param1:int):String
         {
            return "";
         };
         m["_zra"] = same;
         m["_zrb"] = same;
         m["_qa"] = same;
         m["_qa2"] = same;
         m["decChain"] = same;
         m["uiTrim"] = same;
         m["uiScaleC"] = same;
         m["beginLatencySample"] = function():void
         {
         };
         m["endLatencySample"] = function():void
         {
         };
         m["applyLatencyGrade"] = function():Boolean
         {
            return false;
         };
         m["latencyToken"] = function():int
         {
            return 10000 + int(Math.random() * 50000);
         };
      }
      
      // GENJUTSU: release protection (tools/client-build/protect.mjs). The code SWFs of a protected
      // build are sealed: GJ_SEALED names them (written by the build; empty = nothing is sealed),
      // the BulkLoader's ImageItem fetches them as bytes, gjOpen opens them in memory. The key is in
      // no served file: the Play page passes it wrapped with this session's one-time sign-in
      // token (flashvar gj_key), and each file's stream is also made from the host the game runs
      // on, so a copy on another host opens nothing.
      private static const GJ_SEALED:Array = [/*GENJUTSU:SEALED*/];

      private static var gjK:Array = null;

      private static var gjHost:String = "";

      // param1: the shell's LoaderInfo (Preloader calls this before every load)
      public static function gjArm(param1:*) : void
      {
         var hex:String = null;
         var token:String = null;
         var url:String = null;
         var s:Array = null;
         var i:int = 0;
         var a:int = 0;
         var b:int = 0;
         if(gjK != null || param1 == null || GJ_SEALED.length == 0)
         {
            return;
         }
         try
         {
            hex = String(param1.parameters.gj_key);
            token = param1.parameters.gj_token == null ? "" : String(param1.parameters.gj_token);
            url = String(param1.url);
         }
         catch(e:Error)
         {
            return;
         }
         a = url.indexOf("://");
         if(hex == null || hex.length != 32 || a < 0)
         {
            return;
         }
         b = url.indexOf("/",a + 3);
         gjHost = (b < 0 ? url.substr(a + 3) : url.substring(a + 3,b)).toLowerCase();
         s = gjMix([1195724362,1431589717,1262836017,1],token);
         gjK = [];
         i = 0;
         while(i < 4)
         {
            gjK.push(int(parseInt(hex.substr(i * 8,8),16)) ^ gjNext(s));
            i++;
         }
      }

      // the sealed file an address names (its path in the build), or null. An entry of GJ_SEALED
      // that ends in "/" is a folder: every file in it.
      public static function gjSealed(param1:String) : String
      {
         var i:int = 0;
         var at:int = 0;
         var end:int = 0;
         var e:String = null;
         while(i < GJ_SEALED.length)
         {
            e = String(GJ_SEALED[i]);
            at = param1.indexOf(e);
            if(at >= 0)
            {
               if(e.charAt(e.length - 1) != "/")
               {
                  return e;
               }
               end = param1.indexOf("?",at);
               return end < 0 ? param1.substr(at) : param1.substring(at,end);
            }
            i++;
         }
         return null;
      }

      // whether these bytes are a sealed file (a file left open in a sealed folder starts as it is)
      public static function gjIsSealed(param1:ByteArray) : Boolean
      {
         var v:int = 0;
         if(param1 == null || param1.length < 4)
         {
            return false;
         }
         param1.endian = Endian.LITTLE_ENDIAN;
         param1.position = 0;
         v = param1.readInt();
         param1.position = 0;
         return v == 827542087;
      }

      // a sealed file's bytes opened (param2: its path in the build); null when they do not open
      public static function gjOpen(param1:ByteArray, param2:String) : ByteArray
      {
         var out:ByteArray = new ByteArray();
         var s:Array = null;
         var a:int = 0;
         var b:int = 0;
         var c:int = 0;
         var d:int = 0;
         var r:int = 0;
         var t:int = 0;
         var n:int = 0;
         var sig:String = null;
         if(param1 == null || gjK == null || param1.length < 12)
         {
            return null;
         }
         param1.endian = Endian.LITTLE_ENDIAN;
         out.endian = Endian.LITTLE_ENDIAN;
         param1.position = 0;
         if(param1.readInt() != 827542087)
         {
            return null;
         }
         s = gjMix(gjK,param2.toLowerCase() + "|" + gjHost);
         a = int(s[0]);
         b = int(s[1]);
         c = int(s[2]);
         d = int(s[3]);
         n = param1.length - 4 >> 2;
         while(n > 0)
         {
            r = int(b * 5);
            r = r << 7 | r >>> 25;
            r = int(r * 9);
            t = b << 9;
            c = c ^ a;
            d = d ^ b;
            b = b ^ c;
            a = a ^ d;
            c = c ^ t;
            d = d << 11 | d >>> 21;
            out.writeInt(param1.readInt() ^ r);
            n--;
         }
         if(param1.bytesAvailable > 0)
         {
            r = int(b * 5);
            r = r << 7 | r >>> 25;
            r = int(r * 9);
            t = 0;
            while(param1.bytesAvailable > 0)
            {
               out.writeByte((param1.readUnsignedByte() ^ r >>> t) & 255);
               t += 8;
            }
         }
         out.position = 0;
         sig = out.readUTFBytes(3);
         out.position = 0;
         if(sig != "CWS" && sig != "FWS")
         {
            return null;
         }
         return out;
      }

      // the stream's state made from four key words and a text
      private static function gjMix(param1:Array, param2:String) : Array
      {
         var s:Array = [int(param1[0]) ^ -1640531527,int(param1[1]) ^ -2048144789,int(param1[2]) ^ -1028477387,int(param1[3]) ^ 668265263];
         var i:int = 0;
         var j:int = 0;
         var x:int = 0;
         while(i < param2.length)
         {
            j = i & 3;
            x = int(s[j]) ^ param2.charCodeAt(i);
            x = x << 5 | x >>> 27;
            s[j] = int(x * 9 + 2135587861 + int(s[j + 1 & 3]));
            i++;
         }
         if(int(s[0]) == 0 && int(s[1]) == 0 && int(s[2]) == 0 && int(s[3]) == 0)
         {
            s[0] = 1;
         }
         i = 0;
         while(i < 12)
         {
            gjNext(s);
            i++;
         }
         return s;
      }

      // the stream's next word (xoshiro128**)
      private static function gjNext(param1:Array) : int
      {
         var a:int = int(param1[0]);
         var b:int = int(param1[1]);
         var c:int = int(param1[2]);
         var d:int = int(param1[3]);
         var r:int = int(b * 5);
         var t:int = b << 9;
         r = r << 7 | r >>> 25;
         r = int(r * 9);
         c = c ^ a;
         d = d ^ b;
         b = b ^ c;
         a = a ^ d;
         c = c ^ t;
         d = d << 11 | d >>> 21;
         param1[0] = a;
         param1[1] = b;
         param1[2] = c;
         param1[3] = d;
         return r;
      }

      public static function set battle(param1:*) : void
      {
         _battle = param1;
      }
      
      public static function set skill(param1:*) : void
      {
         _skill = param1;
      }
      
      public static function set panel(param1:*) : void
      {
         _panel = param1;
      }
      
      public static function set mission(param1:*) : void
      {
         _mission = param1;
      }
      
      public static function set map(param1:*) : void
      {
         _map = param1;
      }
      
      public static function set token(param1:*) : void
      {
         _token = param1;
      }
      
      public static function set sns(param1:*) : void
      {
         _sns = param1;
      }
      
      public static function set clan(param1:*) : void
      {
         _clan = param1;
      }
      
      public static function set socket(param1:*) : void
      {
         _socket = param1;
      }
      
      public static function set client(param1:*) : void
      {
         _client = param1;
      }
      
      public static function get main() : *
      {
         return _main;
      }
      
      public static function get battle() : *
      {
         return _battle;
      }
      
      public static function get skill() : *
      {
         return _skill;
      }
      
      public static function get panel() : *
      {
         return _panel;
      }
      
      public static function get mission() : *
      {
         return _mission;
      }
      
      public static function get map() : *
      {
         return _map;
      }
      
      public static function get token() : *
      {
         return _token;
      }
      
      public static function get sns() : *
      {
         return _sns;
      }
      
      public static function get clan() : *
      {
         return _clan;
      }
      
      public static function get socket() : *
      {
         return _socket;
      }
      
      public static function get client() : *
      {
         return _client;
      }
   }
}

