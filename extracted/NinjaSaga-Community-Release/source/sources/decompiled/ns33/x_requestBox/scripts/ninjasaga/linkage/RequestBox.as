package ninjasaga.linkage
{
   import bitemycode.facebook.FBUser;
   import com.utils.CreateFilter;
   import com.utils.GF;
   import com.utils.LoadPhoto;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.system.ApplicationDomain;
   import ninjasaga.Account;
   import ninjasaga.Central;
   import ninjasaga.Item;
   import ninjasaga.data.AppData;
   import ninjasaga.data.ButtonData;
   import ninjasaga.data.Timeline;
   
   [SWF(width="960", height="780", backgroundColor="#333333", frameRate="24")]
   public class RequestBox extends MovieClip
   {
      
      public var panel:MovieClip;
      
      private var mc:MovieClip;
      
      private var tag:int = 1;
      
      private var page:int = 1;
      
      private var numPerPage:* = 5;
      
      private var requestListResult:Object;
      
      private var tags:Array = [["battle_heart","request_item","request_item_7th","reduce_train","daily_gift_bag","forge_house","request_material","easter_token_gift","request_item_halloween2016"],["veteran_return"]];
      
      private var friends:Array = [];
      
      private var panelRequest:Array = [];
      
      private var panelRequestTager:int;
      
      private var claimReward:Array = [];
      
      private var rewardPage:int = 1;
      
      private var numPerRewardPage:* = 10;
      
      private var langLibArr:Array = Central.main.langLib.get(1615);
      
      private var dimFilter:ColorMatrixFilter = CreateFilter.getSaturationFilter(0);
      
      public function RequestBox()
      {
         super();
      }
      
      public function show() : void
      {
      }
      
      public function hide(evt:MouseEvent = null) : void
      {
         Central.main.requestData = [];
         Central.panel.getInstance().hide(this);
         Central.main.proc.streamStartEvents();
      }
      
      public function onExit(mc:MovieClip) : void
      {
         Central.main.requestData = [];
         mc.gotoAndStop(Timeline.IDLE);
         Central.panel.getInstance().hide(this);
      }
      
      public function onInit(mc:MovieClip) : void
      {
         this["panel"].stop();
         Central.sns.getFriendList(this.gotFacebookAppFriends);
         this.getRequestList();
      }
      
      private function gotFacebookAppFriends(friends:Array) : void
      {
         friends.push({
            "uid":FBUser.uid,
            "pic_square":FBUser.pic,
            "name":FBUser.username
         });
         this.friends = friends;
      }
      
      private function getRequestList() : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("FacebookService.getRequestList",[Central.main.account.getAccountSessionKey(),Central.main.ACCESS_TOKEN],this.onGetRequestListResult);
      }
      
      private function initRequest(request:Object) : Object
      {
         var friend:Object = null;
         for each(friend in this.friends)
         {
            if(friend.uid == request.friend_uid)
            {
               request.friend_facebook_name = friend.name;
               break;
            }
         }
         request.pic_square = "https://graph.facebook.com/" + request.friend_uid + "/picture?access_token=" + Central.main.ACCESS_TOKEN;
         if(request.sub_request_type)
         {
            request.request_type = request.sub_request_type;
         }
         switch(request.request_type)
         {
            case "reduce_train":
               request.itemName = AppData.lang == AppData.ZH ? "忍術精華" : "Jutsu Essence";
               request.icon = MovieClip(new (Class(ApplicationDomain.currentDomain.getDefinition("item_500")))());
               break;
            case "battle_heart":
               request.itemName = AppData.lang == AppData.ZH ? "戰鬥之心" : "Battle Heart";
               request.icon = MovieClip(new (Class(ApplicationDomain.currentDomain.getDefinition("item_725")))());
               break;
            case "veteran_return":
               request.itemName = AppData.lang == AppData.ZH ? "老手回歸禮物" : "Veteran Return Gift";
               request.icon = MovieClip(new (Class(ApplicationDomain.currentDomain.getDefinition("icon_gift")))());
               break;
            case "request_item":
               request.itemName = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).itemData.name;
               request.icon = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).mc;
               request.icon.width *= 0.65;
               request.icon.height *= 0.65;
               break;
            case "request_item_7th":
               request.itemName = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).itemData.name;
               request.icon = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).mc;
               request.icon.width *= 0.65;
               request.icon.height *= 0.65;
               break;
            case "request_item_halloween2016":
               request.itemName = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).itemData.name;
               request.icon = Item.getDisplayData(this.tmpChange(request.item_id).replace("_","")).mc;
               request.icon.width *= 0.65;
               request.icon.height *= 0.65;
               break;
            case "daily_gift_bag":
               request.controller = "confirm";
               request.itemName = request.gift_type == "0" ? this.tmpChange(request.gift_type) : Item.getDisplayData(this.tmpChange(request.gift_type).replace("_","")).itemData.name;
               request.icon = MovieClip(new (Class(ApplicationDomain.currentDomain.getDefinition("sendGift")))());
               break;
            case "forge_house":
            case "request_material":
               request.itemName = AppData.lang == AppData.ZH ? "狩人晶石" : "Crystal of Kari";
               request.icon = MovieClip(new (Class(ApplicationDomain.currentDomain.getDefinition("item_635")))());
               break;
            case "easter_token_gift":
               request.itemName = AppData.lang == AppData.ZH ? "復活節禮物" : "Easter Gift";
               request.icon = Central.main.toolkit.getDisplayData("token2").mc;
               request.icon.width *= 0.8;
               request.icon.height *= 0.8;
               request.icon.y += 10;
               request.icon["txt"].text = "";
         }
         if(request.controller == "confirm")
         {
            request.nameTxt = "<font color=\'#009900\'><b>";
            request.nameTxt += AppData.lang == AppData.ZH ? "收到[Item]!" : "[Item] Received!";
            request.nameTxt += "</b></font>";
            request.dspTxt = AppData.lang == AppData.ZH ? "[Facebook Name]剛剛送了[Item]給你!" : "[Facebook Name] just gave you [Item]!";
         }
         else
         {
            request.nameTxt = "<font color=\'#FF3300\'><b>";
            request.nameTxt += AppData.lang == AppData.ZH ? "需要[Item]!" : "[Item] Needed!";
            request.nameTxt += "</b></font>";
            request.dspTxt = AppData.lang == AppData.ZH ? "[Facebook Name]需要[Item]!" : "[Facebook Name] needs [Item]!";
         }
         var nameTxt:* = request.friend_facebook_name ? request.friend_facebook_name : (AppData.lang == AppData.ZH ? "你的朋友" : "Your friend");
         request.nameTxt = request.nameTxt.replace("[Facebook Name]",nameTxt);
         request.dspTxt = request.dspTxt.replace("[Facebook Name]",nameTxt);
         request.nameTxt = request.nameTxt.replace("[Item]",request.itemName);
         request.dspTxt = request.dspTxt.replace("[Item]",request.itemName);
         return request;
      }
      
      private function onGetRequestListResult(response:Object) : void
      {
         var request:Object = null;
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            this.requestListResult = response;
            for each(request in this.requestListResult.requests)
            {
               this.initRequest(request);
            }
            this.gotoShow();
         }
      }
      
      public function gotoHide(evt:MouseEvent = null) : void
      {
         Central.main.currRequest = this.requestListResult.requests.length;
         Central.main.updateMapSideBtn();
         this["panel"].gotoAndPlay(Timeline.EXIT);
      }
      
      public function gotoShow() : void
      {
         this["panel"].gotoAndPlay(Timeline.SHOW);
      }
      
      public function onShow(mc:MovieClip) : void
      {
         var rowMc:MovieClip = null;
         this.mc = mc["panelMC"];
         this.mc["titleTxt"].text = AppData.lang == AppData.ZH ? "請求收件匣" : "Request Inbox";
         this.mc["btnClose"].addEventListener(MouseEvent.CLICK,this.gotoHide);
         this.mc["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         this.mc["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changePage);
         for(var i:int = 0; i < this.numPerPage; i++)
         {
            rowMc = this.mc["row" + i];
            rowMc["closeBtn"].addEventListener(MouseEvent.CLICK,this.ignoreGift);
         }
         for(var j:int = 0; j < this.tags.length; j++)
         {
            this.mc["tag" + j].buttomMode = true;
            this.mc["tag" + j].addEventListener(MouseEvent.CLICK,this.changeTag);
         }
         this.updatePanel(0,1);
         this.mc["btnGetAll"].visible = this.requestListResult.view;
         this.mc["btnClearAll"].visible = this.requestListResult.view;
      }
      
      private function changeTag(evt:MouseEvent) : void
      {
         this.updatePanel(int(evt.currentTarget.name.replace("tag","")),1);
      }
      
      private function updateRequests(requests:Array, remain:Object) : *
      {
         var request:Object = null;
         this.requestListResult.requests = [];
         if(requests)
         {
            this.requestListResult.requests = requests;
         }
         this.requestListResult.remain = remain;
         for each(request in this.requestListResult.requests)
         {
            this.initRequest(request);
         }
         this.updatePanel(this.tag,this.page);
      }
      
      private function updateRewards(reward:*) : void
      {
         var i:int = 0;
         this.claimReward = [];
         if(reward)
         {
            reward = reward.toString();
            reward = reward.split(",");
            for(i = 0; i < reward.length; i++)
            {
               this.claimReward.push(this.tmpChange(reward[i]));
            }
         }
      }
      
      private function acceptAllGift(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("RequestIndexService.acceptGiftAll",[Account.getAccountSessionKey(),Central.main.ACCESS_TOKEN,this.tags[this.tag].toString(),FBUser.username,AppData.lang],this.acceptAllGiftResponse);
      }
      
      private function acceptAllGiftResponse(response:Object) : void
      {
         Central.main.hideAmfLoading();
         if(response.error > 0)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "背包已滿!" : "Inventory Full!");
         }
         if(Central.main.validateAmfResponse(response))
         {
            this.updateRequests(response.request,response.remain);
            this.updateRewards(response.rewards);
            this.showRewardPopup(response.error == 0);
         }
      }
      
      private function ignoreAllGift(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         Central.main.amfClient.service("RequestIndexService.ignoreGiftAll",[Account.getAccountSessionKey(),Central.main.ACCESS_TOKEN,this.tags[this.tag].toString(),FBUser.username,AppData.lang],this.ignoreAllGiftResponse);
      }
      
      private function ignoreAllGiftResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            this.updateRequests(response.request,response.remain);
         }
      }
      
      private function acceptGift(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         this.panelRequestTager = int(evt.currentTarget.parent.name.replace("row",""));
         var request:Object = this.panelRequest[this.panelRequestTager];
         Central.main.amfClient.service("RequestIndexService.acceptGift",[Account.getAccountSessionKey(),request,FBUser.username,AppData.lang],this.acceptGiftResponse);
      }
      
      private function acceptGiftResponse(response:Object) : void
      {
         var request:* = undefined;
         var remain:int = 0;
         var needRemain:Boolean = false;
         Central.main.hideAmfLoading();
         if(response.error > 0)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "背包已滿!" : "Inventory Full!");
            return;
         }
         if(Central.main.validateAmfResponse(response))
         {
            request = this.panelRequest[this.panelRequestTager];
            remain = int(this.requestListResult.remain[request.request_type]);
            needRemain = Boolean(remain) && request.controller == "confirm";
            if(needRemain)
            {
               --this.requestListResult.remain[request.request_type];
            }
            this.deleteRequest(request);
            this.updatePanel(this.tag,this.page);
            this.updateRewards(response.reward);
            this.showRewardPopup(response.error == 0);
         }
      }
      
      private function ignoreGift(evt:MouseEvent) : void
      {
         Central.main.showAmfLoading();
         this.panelRequestTager = int(evt.currentTarget.parent.name.replace("row",""));
         var request:Object = this.panelRequest[this.panelRequestTager];
         Central.main.amfClient.service("RequestIndexService.ignoreGift",[Account.getAccountSessionKey(),request,FBUser.username,AppData.lang],this.ignoreGiftResponse);
      }
      
      private function ignoreGiftResponse(response:Object) : void
      {
         if(Central.main.validateAmfResponse(response))
         {
            Central.main.hideAmfLoading();
            this.deleteRequest(this.panelRequest[this.panelRequestTager]);
            this.updatePanel(this.tag,this.page);
         }
      }
      
      private function deleteRequest(request:Object) : void
      {
         var requestO:Object = null;
         for(var i:int = 0; i < this.requestListResult.requests.length; i++)
         {
            requestO = this.requestListResult.requests[i];
            if(request.friend_account_id == requestO.friend_account_id && request.friend_uid == requestO.friend_uid && request.controller == requestO.controller && request.request_type == requestO.request_type)
            {
               this.requestListResult.requests.splice(i,1);
               return;
            }
         }
      }
      
      private function showRewardPopup(info:Boolean) : void
      {
         var i:* = undefined;
         var tmpArr:Array = null;
         var iconData:Object = null;
         if(this.claimReward.length == 0)
         {
            return;
         }
         for each(i in this.claimReward)
         {
            tmpArr = i.split("_");
            iconData = Central.main.toolkit.getDisplayData(tmpArr[0] + tmpArr[1]);
            Central.main.toolkit.DisplayDataAddInventory(iconData);
         }
         Central.main.updateMenu();
         if(info)
         {
            Central.main.showInfo(AppData.lang == AppData.ZH ? "獲得獎勵" : "Get Reward");
         }
         this["panel"]["panelMC"]["popupRewardMc"].gotoAndPlay("show");
      }
      
      public function onRewardPopup(mc:MovieClip) : void
      {
         mc = mc["popupPanelMc"];
         Central.main.initButton(mc["okBtn"],this.hideRewardPopup,ButtonData.OK);
         mc["titleTxt"].text = AppData.lang == AppData.ZH ? "獎勵" : "Reward";
         mc["btnPrevPage"].addEventListener(MouseEvent.CLICK,this.changeRewardPage);
         mc["btnNextPage"].addEventListener(MouseEvent.CLICK,this.changeRewardPage);
         this.updateRewardPanel();
      }
      
      private function changeRewardPage(evt:MouseEvent = null) : void
      {
         switch(evt.currentTarget.name)
         {
            case "btnNextPage":
               this.updateRewardPanel(this.rewardPage + 1);
               break;
            case "btnPrevPage":
               this.updateRewardPanel(this.rewardPage - 1);
         }
      }
      
      private function hideRewardPopup(evt:MouseEvent = null) : void
      {
         this["panel"]["panelMC"]["popupRewardMc"].gotoAndPlay("exit");
         this.rewardPage = 1;
         this.claimReward = [];
      }
      
      private function updateRewardPanel(page:int = 1) : void
      {
         var index:int = 0;
         var tmpArr:Array = null;
         var mc:MovieClip = this.mc["popupRewardMc"]["popupPanelMc"];
         var pageMax:int = Math.ceil(this.claimReward.length / this.numPerRewardPage);
         page = page < pageMax ? page : pageMax;
         this.rewardPage = page;
         mc["btnPrevPage"].visible = page > 1;
         mc["btnNextPage"].visible = page < this.claimReward.length / this.numPerRewardPage;
         mc["pageTxt"].text = page + "/" + pageMax;
         for(var i:int = 0; i < this.numPerRewardPage; i++)
         {
            mc["rewardIcon_" + i].visible = false;
         }
         for(var j:int = 0; j < this.numPerRewardPage; j++)
         {
            index = j + (this.rewardPage - 1) * this.numPerRewardPage;
            if(index == this.claimReward.length)
            {
               break;
            }
            mc["rewardIcon_" + j].visible = true;
            tmpArr = this.claimReward[index].split("_");
            Central.main.showIconData(mc["rewardIcon_" + j],tmpArr[0] + tmpArr[1],tmpArr[2] ? tmpArr[2] : "1");
         }
      }
      
      private function changePage(evt:MouseEvent = null) : void
      {
         switch(evt.currentTarget.name)
         {
            case "btnNextPage":
               this.updatePanel(this.tag,this.page + 1);
               break;
            case "btnPrevPage":
               this.updatePanel(this.tag,this.page - 1);
         }
      }
      
      private function updatePanel(tag:int, page:int) : void
      {
         var request:Object = null;
         var index:int = 0;
         var rowMc:MovieClip = null;
         var remain:int = 0;
         var child:* = undefined;
         var needRemain:Boolean = false;
         var types:Array = this.tags[tag];
         var requests:Array = [];
         for each(request in this.requestListResult.requests)
         {
            if(types.indexOf(request.request_type) >= 0 || types.indexOf("all") >= 0)
            {
               requests.push(request);
            }
         }
         this.updateBtn(this.mc["btnGetAll"],this.acceptAllGift,AppData.lang == AppData.ZH ? "全部同意" : "Get All",requests.length > 0);
         this.updateBtn(this.mc["btnClearAll"],this.ignoreAllGift,AppData.lang == AppData.ZH ? "全部拒絕" : "Clear All",requests.length > 0);
         var pageMax:int = Math.ceil(requests.length / this.numPerPage);
         page = page < pageMax ? page : pageMax;
         this.page = page;
         this.tag = tag;
         this.panelRequest = [];
         for(var i:int = 0; i < this.numPerPage; i++)
         {
            index = (page - 1) * this.numPerPage + i;
            if(index < 0)
            {
               index = 0;
            }
            rowMc = this.mc["row" + i];
            if(index < requests.length)
            {
               GF.removeAllChild(rowMc["iconHolder"]);
               GF.removeAllChild(rowMc["photoHolder"]);
               rowMc.visible = true;
               request = requests[index];
               this.panelRequest.push(request);
               rowMc["nameTxt"].htmlText = request.nameTxt;
               rowMc["dspTxt"].text = request.dspTxt;
               remain = -1;
               for(child in this.requestListResult.remain)
               {
                  if(child == request.request_type)
                  {
                     remain = int(this.requestListResult.remain[request.request_type]);
                  }
               }
               trace("request.request_type = " + request.request_type);
               trace("this.requestListResult.remain[request.request_type] = " + this.requestListResult.remain[request.request_type]);
               needRemain = remain >= 0 && request.controller == "confirm";
               this.updateBtn(rowMc["btn1"],this.acceptGift,request.controller == "confirm" ? (AppData.lang == AppData.ZH ? "接收" : "Accept") : (AppData.lang == AppData.ZH ? "發送" : "Send"),!needRemain || remain > 0,!needRemain || remain > 0 ? null : "You have not remain");
               if(needRemain)
               {
                  rowMc["btn1"]["txt"].text += "(" + remain + ")";
               }
               rowMc["iconHolder"].addChild(request.icon);
               if(request.pic_square == "" || !request.pic_square)
               {
                  rowMc["photoHolder"].addChild(new DummyPhoto());
               }
               else if(request.pic_square == "photo_system")
               {
                  rowMc["photoHolder"].addChild(new photo_system());
               }
               else
               {
                  LoadPhoto.getInstance().load(request.pic_square,rowMc["photoHolder"]);
               }
            }
            else
            {
               rowMc.visible = false;
            }
         }
         this.mc["btnPrevPage"].visible = page > 1;
         this.mc["btnNextPage"].visible = page < requests.length / this.numPerPage;
         this.mc["pageTxt"].text = page + "/" + pageMax;
         for(var j:int = 0; j < this.tags.length; j++)
         {
            this.mc["tag" + j].gotoAndStop("unselect");
         }
         this.mc["tag" + tag].gotoAndStop("select");
      }
      
      private function updateBtn(mc:MovieClip, func:Function, txt:String, visible:Boolean, tooltip:String = null) : *
      {
         Central.main.disableButton(mc,func,txt);
         mc.filters = [this.dimFilter];
         if(visible)
         {
            Central.main.initButton(mc,func,txt);
            mc.filters = null;
         }
         Central.main.hideDynamicTooltip(mc);
         if(tooltip)
         {
            Central.main.showDynamicTooltip(mc,"<font size=\'16\'>" + tooltip + "</font>");
         }
      }
      
      private function tmpChange(str:String) : String
      {
         var iconCls:Class = null;
         switch(str)
         {
            case "0":
               return AppData.lang == AppData.ZH ? "神秘禮物" : "Secret Gift";
            case "1":
               return "item_549";
            case "2":
               return "gold_500";
            case "3":
               return "item_635";
            case "4":
               return "item_500";
            case "5":
               return "item_513";
            case "6":
               return "item_732";
            case "7":
               return "item_724";
            case "8":
               return "";
            case "9":
               return "";
            case "10":
               return "item_509";
            case "11":
               return "item_64";
            case "12":
               return "item_66";
            case "13":
               return "item_41";
            case "14":
               return "item_45";
            case "15":
               return "";
            case "16":
               return "";
            case "17":
               return "";
            case "18":
               return "";
            case "19":
               return "";
            case "20":
               return "token_1";
            case "21":
               return "token_5";
            case "22":
               return "gold_100";
            case "23":
               return "gold_500";
            case "24":
               return "gold_1000";
            case "25":
               return "item_41";
            case "26":
               return "item_45";
            case "27":
               return "item_49";
            case "28":
               return "item_64";
            case "29":
               return "item_66";
            case "30":
               return "item_69";
            case "31":
               return "item_71";
            case "32":
               return "item_79";
            case "33":
               return "item_513";
            case "34":
               return "item_514";
            case "35":
               return "item_515";
            case "36":
               return "item_509";
            case "37":
               return "item_500";
            case "38":
               return "";
            case "39":
               return "";
            case "40":
               return "gold_100";
            case "41":
               return "xp_1";
            case "42":
               return "token_1";
            case "43":
               return "tp_1";
            case "44":
               return "item_815";
            case "45":
               return "item_778";
            case "46":
               return "item_779";
            case "47":
               return "item_785";
            case "48":
               return "item_786";
            case "49":
               return "item_792";
            case "50":
               return "item_793";
            case "51":
               return "item_799";
            case "52":
               return "item_800";
            case "53":
               return "item_806";
            case "54":
               return "item_807";
            case "55":
               return "item_776";
            case "56":
               return "item_783";
            case "57":
               return "item_790";
            case "58":
               return "item_797";
            case "59":
               return "item_804";
            case "60":
               return "fk_1";
            case "61":
               return "";
            case "62":
               return "";
            case "63":
               return "";
            case "64":
               return "";
            case "65":
               return "";
            case "66":
               return "";
            case "67":
               return "";
            case "68":
               return "gold_100";
            case "69":
               return "";
            case "70":
               return "";
            case "":
               return "";
            case "71":
               return "item_977";
            case "72":
               return "item_978";
            case "73":
               return "item_979";
            case "74":
               return "item_980";
            case "75":
               return "item_981";
            case "76":
               return "item_982";
            case "77":
               return "item_983";
            case "78":
               return "item_984";
            case "79":
               return "item_985";
            case "80":
               return "item_986";
            case "81":
               return "item_987";
            case "82":
               return "item_988";
            case "83":
               return "item_1001";
            case "84":
               return "item_1002";
            case "85":
               return "item_989";
            case "86":
               return "item_990";
            case "87":
               return "item_991";
            case "88":
               return "item_992";
            case "89":
               return "item_993";
            default:
               trace("can\'t change " + str);
               return str;
         }
      }
   }
}

