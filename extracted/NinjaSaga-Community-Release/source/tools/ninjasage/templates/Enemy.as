// GENJUTSU: class of an enemy ported from Ninja Sage (tools/ninjasage/port_enemies.py), made
// from the data-driven 3.3 enemy Ene_341 (stats and jutsu from ENEMY_DATA, setEnemyAttribute).
package
{
   import com.utils.GF;
   import com.utils.NumberUtil;
   import flash.display.MovieClip;
   import ninjasaga.Central;
   import ninjasaga.data.DBCharacterData;
   import ninjasaga.data.Formula;
   public dynamic class {CLASS} extends EnemyBase
   {
      
      public var effectMc:MovieClip;
      
      public var hitAreaMc:MovieClip;
      
      private var EnemyId:String = "{ENEMY_ID}";
      
      private var SkillArray:Array = [];
      
      private var target:*;
      
      private var MaxPiority:int = 6;
      
      private var BaseDmg:int = 0;
      
      private var enemyObj:Object;
      
      public function {CLASS}()
      {
         {FRAME_SCRIPTS}
         var tmpArr:Array = Central.main.ENEMY_DATA.toArray();
         for(var a:* = 0; a < tmpArr.length; a++)
         {
            if(tmpArr[a].id == this.EnemyId)
            {
               this.enemyObj = tmpArr[a];
            }
         }
         this._enemyType = this.enemyObj.type;
         this._maxLevel = this.enemyObj.maxLevel;
         this._minLevel = this.enemyObj.minLevel;
         this.MaxPiority = this.enemyObj.skill.length;
         super();
         this.SkillArray = setEnemyAttribute(this.enemyObj);
         // Ninja Sage clips without a hit area (Ramadhan's Ghost Spectre): 3.3's battle measures
         // one (CharacterDisplay.getHitArea), so an invisible one the size of the clip
         if(this.hitAreaMc == null)
         {
            var box:* = this.getBounds(this);
            this.hitAreaMc = new MovieClip();
            this.hitAreaMc.graphics.beginFill(0,0);
            this.hitAreaMc.graphics.drawRect(box.x,box.y,Math.max(1,box.width),Math.max(1,box.height));
            this.hitAreaMc.graphics.endFill();
            this.hitAreaMc.mouseEnabled = false;
            this.addChild(this.hitAreaMc);
         }
      }
      
      public function LoadSkillData(pos:int, enemyClass:Object) : Object
      {
         var battleAction:Object = null;
         var effect:Object = null;
         var heal:int = 0;
         var damage:int = Formula.calcDamage({"damage":this._damage});
         enemyClass.battleSkillCooldown[this.SkillArray[pos].name] = this.SkillArray[pos].Cooldown;
         if(this.SkillArray[pos].name != "")
         {
            Central.main.showInfo(this.SkillArray[pos].name);
         }
         damage = Formula.calcDamage({"damage":this.SkillArray[pos].dmg});
         heal = int(this.SkillArray[pos].heal);
         effect = this.SkillArray[pos].effect;
         battleAction = {
            "action":this.SkillArray[pos].action,
            "animation":this.SkillArray[pos].animation,
            "posType":this.SkillArray[pos].posType,
            "dmg":damage,
            "effect":effect,
            "target":this.SkillArray[pos].target,
            "heal":heal,
            "gj_effects":this.enemyObj.skill[pos].gj_effects
         };
         this.target = this.CheckSkillTarget(this.SkillArray[pos].target,enemyClass);
         return battleAction;
      }
      
      public function CheckSkillTarget(targetType:String, enemyClass:Object) : *
      {
         var tmptarget:* = undefined;
         var caltarget:* = undefined;
         var threat:Object = null;
         var i:* = undefined;
         var j:uint = 0;
         threat = enemyClass.getThreat();
         var targetList:Array = [];
         var partyArr:Array = Central.battle.partyArr;
         if(threat[Central.main.getMainChar().getData(DBCharacterData.ID)])
         {
            targetList.push({
               "char":Central.main.getMainChar(),
               "threat":threat[Central.main.getMainChar().getData(DBCharacterData.ID)].total,
               "hp":Central.main.getMainChar().getData(DBCharacterData.HP)
            });
         }
         else
         {
            targetList.push({
               "char":Central.main.getMainChar(),
               "threat":0,
               "hp":Central.main.getMainChar().getData(DBCharacterData.HP)
            });
         }
         if(partyArr != null)
         {
            for(i = 0; i < partyArr.length; i++)
            {
               if(!partyArr[i].isDead)
               {
                  if(threat[partyArr[i].getData(DBCharacterData.ID)])
                  {
                     targetList.push({
                        "char":partyArr[i],
                        "threat":threat[partyArr[i].getData(DBCharacterData.ID)].total,
                        "hp":partyArr[i].getData(DBCharacterData.HP)
                     });
                  }
                  else
                  {
                     targetList.push({
                        "char":partyArr[i],
                        "threat":0,
                        "hp":partyArr[i].getData(DBCharacterData.HP)
                     });
                  }
               }
            }
         }
         if(targetList.length == 0)
         {
            if(targetType == "self")
            {
               return enemyClass;
            }
            return null;
         }
         switch(targetType)
         {
            case "self":
               tmptarget = enemyClass;
               break;
            case "threat_1":
               targetList.sortOn("threat",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               break;
            case "threat_2":
               targetList.sortOn("threat",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               if(targetList[1])
               {
                  tmptarget = targetList[1].char;
               }
               break;
            case "threat_3":
               targetList.sortOn("threat",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               if(targetList[2])
               {
                  tmptarget = targetList[2].char;
               }
               break;
            case "hp_1":
               targetList.sortOn("hp",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               break;
            case "hp_2":
               targetList.sortOn("hp",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               if(targetList[1])
               {
                  tmptarget = targetList[1].char;
               }
               break;
            case "hp_3":
               targetList.sortOn("hp",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               if(targetList[2])
               {
                  tmptarget = targetList[2].char;
               }
               break;
            case "all":
               targetList.sortOn("threat",Array.NUMERIC | Array.DESCENDING);
               tmptarget = targetList[0].char;
               break;
            case "player":
               for(j = 0; j < targetList.length; j++)
               {
                  if(targetList[j].char.getData(DBCharacterData.ID) == Central.main.getMainChar().getData(DBCharacterData.ID))
                  {
                     tmptarget = targetList[j].char;
                     break;
                  }
               }
               if(targetList.length <= 0)
               {
                  tmptarget = null;
               }
            default:
               tmptarget = null;
         }
         return tmptarget;
      }
      
      public function CheckSkillCooldown(pos:int, enemyClass:Object) : Boolean
      {
         var isCooldown:Boolean = false;
         isCooldown = true;
         return Boolean(enemyClass.isBattleSkillCooldown(this.SkillArray[pos].name));
      }
      
      public function CheckBuffActive(pos:int, enemyClass:Object) : Boolean
      {
         var isActive:Boolean = false;
         isActive = true;
         return Boolean(enemyClass.isBattleBuffActive(this.SkillArray[pos].effect.type));
      }
      
      public function getBattleAction() : Object
      {
         var battleAction:Object = null;
         var effect:Object = null;
         var i:uint = 0;
         var x:uint = 0;
         var threat:Object = null;
         var myHealthPercentage:Number = NaN;
         var enemyClass:* = undefined;
         var checkLock:Object = null;
         var checkLockType:* = undefined;
         var targetList:Array = null;
         var partyArr:Array = null;
         var randomValue:int = 0;
         var damage:int = Formula.calcDamage({"damage":this._damage});
         var chance:Number = NumberUtil.getRandom();
         var enemyArr:Array = Central.battle.enemyArr;
         for(i = 0; i < enemyArr.length; i++)
         {
            if(enemyArr[i].getData(DBCharacterData.ID) == this._dbCharacter.character_id)
            {
               myHealthPercentage = enemyArr[i].hp / enemyArr[i].maxHP;
               enemyClass = enemyArr[i];
               break;
            }
         }
         threat = enemyClass.getThreat();
         for(var p:* = 0; p < this.enemyObj.skill.length; p++)
         {
            checkLock = this.enemyObj.skill[p];
            for(checkLockType in checkLock)
            {
               if(checkLockType == "hp_limit")
               {
                  if(myHealthPercentage <= checkLock[checkLockType])
                  {
                     this.SkillArray[p].lock = false;
                  }
               }
               if(checkLockType == "lv_limit")
               {
                  if(this._dbCharacter.character_level >= checkLock[checkLockType])
                  {
                     this.SkillArray[p].lock = false;
                  }
               }
            }
         }
         battleAction = null;
         for(x = 1; x <= this.MaxPiority; x++)
         {
            if(battleAction == null)
            {
               for(i = 0; i < this.SkillArray.length; i++)
               {
                  if(battleAction == null && !this.CheckSkillCooldown(i,enemyClass) && this.SkillArray[i].lock == false && this.SkillArray[i].priority == x)
                  {
                     battleAction = this.LoadSkillData(i,enemyClass);
                     break;
                  }
               }
            }
         }
         if(battleAction == null)
         {
            battleAction = this.LoadSkillData(0,enemyClass);
         }
         if(this.target == null)
         {
            targetList = [];
            partyArr = Central.battle.partyArr;
            if(partyArr != null)
            {
               for(i = 0; i < partyArr.length; i++)
               {
                  if(!partyArr[i].isDead)
                  {
                     targetList.push(partyArr[i]);
                  }
               }
            }
            if(chance >= 0.3 && targetList.length > 0)
            {
               randomValue = Math.floor(NumberUtil.randomNumber(0,targetList.length - 0.001));
               this.target = targetList[randomValue];
            }
            else
            {
               this.target = Central.main.getMainChar();
            }
         }
         Central.battle.setDefender(this.target);
         return battleAction;
      }
      
      public function playSpecialEffect() : void
      {
         var effect:MovieClip = this["fullScreenEffect"];
         GF.removeParent(effect);
         Central.battle.addSpecialEffect(effect);
      }
      
{FRAME_FUNCS}
   }
}

