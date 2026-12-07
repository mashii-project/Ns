package ninjasaga.linkage
{
   import com.utils.Out;
   import flash.display.MovieClip;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class FacebookConnector extends MovieClip
   {
      
      private var accessToken:String;
      
      public function FacebookConnector()
      {
         super();
      }
      
      public function setAccessToken(param1:String) : void
      {
         this.accessToken = param1;
      }
      
      public function getAppFriends(param1:Function) : void
      {
         var _loc2_:ConnectionInstance = null;
         if(this.accessToken)
         {
            _loc2_ = new ConnectionInstance(this.accessToken);
            _loc2_.getAppFriends(param1);
         }
         else
         {
            Out.error(this,"getAppFriends :: no access token");
         }
      }
   }
}

import com.adobe.serialization.json.JSON;
import com.utils.Out;
import flash.events.*;
import flash.net.*;
import ninjasaga.Central;

class ConnectionInstance
{
   
   private var accessToken:String;
   
   private var getFriendsCallback:Function;
   
   private var FB_GRAPH_API:String = "https://graph.facebook.com/";
   
   private var url:String = "";
   
   private var getNext:Boolean = false;
   
   private var constructedFriendList:Array = [];
   
   public function ConnectionInstance(param1:String)
   {
      super();
      this.accessToken = param1;
   }
   
   public static function printObject(param1:*, param2:int = 0, param3:String = "") : *
   {
      var tabs:String;
      var i:int = 0;
      var child:* = undefined;
      var childOutput:String = null;
      var obj:* = param1;
      var level:int = param2;
      var outputStr:String = param3;
      if(obj == null)
      {
         return "null";
      }
      tabs = "";
      try
      {
         i = 0;
         while(i < level)
         {
            tabs += "\t";
            i++;
         }
         for(child in obj)
         {
            outputStr += tabs + "[" + child + "] => " + obj[child];
            childOutput = printObject(obj[child],level + 1);
            if(childOutput != "")
            {
               outputStr += " {\n" + childOutput + tabs + "}";
            }
            outputStr += "\n";
         }
      }
      catch(err:Error)
      {
         trace("General Fucntion Error :: printObject :: " + err.getStackTrace());
         outputStr = "";
      }
      return outputStr;
   }
   
   public function getAppFriends(param1:Function) : void
   {
      this.getFriendsCallback = param1;
      var _loc2_:URLRequest = new URLRequest();
      if(this.url != "")
      {
         _loc2_.url = this.url;
         this.url = "";
      }
      else
      {
         _loc2_.url = this.FB_GRAPH_API + "me/friends?access_token=" + this.accessToken + "&limit=500";
      }
      var _loc3_:URLLoader = new URLLoader();
      _loc3_.addEventListener(Event.COMPLETE,this.getFriendsResponse);
      _loc3_.addEventListener(Event.OPEN,this.openHandler);
      _loc3_.addEventListener(ProgressEvent.PROGRESS,this.progressHandler);
      _loc3_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.securityErrorHandler);
      _loc3_.addEventListener(HTTPStatusEvent.HTTP_STATUS,this.httpStatusHandler);
      _loc3_.addEventListener(IOErrorEvent.IO_ERROR,this.ioErrorHandler);
      _loc3_.load(_loc2_);
   }
   
   private function getFriendsResponse(param1:Event) : void
   {
      var response:Object = null;
      var friendList:Array = null;
      var i:int = 0;
      var userObj:Object = null;
      var evt:Event = param1;
      if(evt.target.data)
      {
         try
         {
            response = JSON.parse(evt.target.data);
            friendList = response.data;
            if(!this.getNext)
            {
               this.constructedFriendList = [];
            }
            i = 0;
            while(i < friendList.length)
            {
               userObj = {};
               userObj.uid = friendList[i].id;
               userObj.name = friendList[i].name;
               userObj.pic_square = this.FB_GRAPH_API + friendList[i].id + "/picture?access_token=" + this.accessToken + "&limit=500";
               this.constructedFriendList.push(userObj);
               i++;
            }
            if(response.paging.next)
            {
               this.url = response.paging.next;
               this.getNext = true;
               this.getAppFriends(this.getFriendsCallback);
            }
            else
            {
               this.getNext = false;
               this.getFriendsCallback(this.constructedFriendList);
            }
         }
         catch(e:Error)
         {
            Central.main.amfClient.service("ReportService.reportFriendError",[evt.target.data],Central.main.reportServiceResponse);
         }
      }
   }
   
   private function openHandler(param1:Event) : void
   {
   }
   
   private function progressHandler(param1:ProgressEvent) : void
   {
   }
   
   private function securityErrorHandler(param1:SecurityErrorEvent) : void
   {
      Out.error(this,"securityErrorHandler: " + param1);
   }
   
   private function httpStatusHandler(param1:HTTPStatusEvent) : void
   {
   }
   
   private function ioErrorHandler(param1:IOErrorEvent) : void
   {
      Out.error(this,"ioErrorHandler: " + param1);
   }
}
