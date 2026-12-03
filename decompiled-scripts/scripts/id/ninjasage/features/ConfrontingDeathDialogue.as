package id.ninjasage.features
{
   import Managers.AppManager;
   import Storage.GameData;
   import com.utils.GF;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.geom.ColorTransform;
   
   public dynamic class ConfrontingDeathDialogue extends MovieClip
   {
      
      public var panelMC:MovieClip;
      
      private var dialogueData:Array;
      
      private var currentState:String;
      
      private var currentIndex:int = 0;
      
      public function ConfrontingDeathDialogue(param1:*, param2:*)
      {
         super();
         this.panelMC = param1.panelMC;
         this.currentState = param2;
         this.dialogueData = GameData.get("confrontingdeath2025").dialogues[param2];
         this.initDialogue();
      }
      
      private function initDialogue() : void
      {
         this.panelMC.clickmask.addEventListener(MouseEvent.CLICK,this.nextDialogue);
         this.panelMC.npc_name_left.text = "";
         this.panelMC.npc_name_right.text = "";
         this.panelMC.dialogueTxt.text = "";
         this.panelMC.bg.gotoAndStop(1);
         this.panelMC.npc_left.gotoAndStop(2);
         this.panelMC.npc_right.gotoAndStop(2);
         this.updateDialogue();
      }
      
      private function updateDialogue() : void
      {
         if(this.currentIndex >= this.dialogueData.length)
         {
            if(this.currentState == "scene_1")
            {
               AppManager.getInstance().main.startConfrontingDeathBattle("battle_1");
            }
            else if(this.currentState == "scene_2")
            {
               AppManager.getInstance().main.startConfrontingDeathBattle("battle_2");
            }
            this.destroy();
            return;
         }
         var _loc1_:Object = this.dialogueData[this.currentIndex];
         if(_loc1_.position == "left")
         {
            this.panelMC.npc_name_left.text = _loc1_.npc;
            this.panelMC.npc_left.gotoAndStop(_loc1_.npc);
            this.applyColorEffect(this.panelMC.npc_left,1,1,1);
            this.applyColorEffect(this.panelMC.npc_right,0.4,0.4,0.4);
         }
         else
         {
            this.panelMC.npc_name_right.text = _loc1_.npc;
            this.panelMC.npc_right.gotoAndStop(_loc1_.npc);
            this.applyColorEffect(this.panelMC.npc_right,1,1,1);
            this.applyColorEffect(this.panelMC.npc_left,0.4,0.4,0.4);
         }
         this.panelMC.dialogueTxt.text = _loc1_.dialogue;
         if(_loc1_.hasOwnProperty("scene"))
         {
            this.panelMC.bg.gotoAndStop(_loc1_.scene);
         }
      }
      
      private function nextDialogue(param1:MouseEvent) : void
      {
         ++this.currentIndex;
         this.updateDialogue();
      }
      
      public function applyColorEffect(param1:MovieClip, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc5_:ColorTransform = new ColorTransform(param2,param3,param4,1,1,1,1,0);
         param1.transform.colorTransform = _loc5_;
      }
      
      private function closePanel(param1:MouseEvent) : void
      {
         this.destroy();
      }
      
      public function destroy() : void
      {
         this.panelMC.clickmask.removeEventListener(MouseEvent.CLICK,this.nextDialogue);
         this.currentState = null;
         this.dialogueData = null;
         GF.removeAllChild(this.panelMC);
         this.panelMC = null;
      }
   }
}

