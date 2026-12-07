package
{
   import ninjasaga.data.AppData;
   
   public final class Mission_01_Language
   {
      
      public var textArr:Array = new Array();
      
      public function Mission_01_Language()
      {
         super();
         switch(AppData.lang)
         {
            case AppData.PT:
               this.textArr[0] = "[playername]! Amanhã terás o teu exame final na Academia. Se queres passar o exame, precisas aprender, primeiro, o básico.";
               this.textArr[1] = "Existem muitos tipos diferentes de ferramentas e armas usadas pelos Ninjas. Aqui! Toma este Kunai! Pratica o teu ataque normal usando esta arma.";
               this.textArr[2] = "Ninjutsu, Taijutsu e Genjutsu são os três primeiros Jutsus que um aprendiz como tu aprende. Conforme fores melhorando as tuas habilidades irás aprender as outras técnicas.";
               this.textArr[3] = " Para puderes usar uma habilidade tens de ter quantidade suficiente de Chakra. É um bom exercício carregar os teus Chakra, na maioria das vezes.";
               this.textArr[4] = "Às vezes, deves correr em retirada se os inimigos te superam em número.";
               this.textArr[5] = "Parabéns! Passaste o Teste da Academia. Estiveste muito bem! Este era o teu verdadeiro exame da academia. Foste promovido a Genin.";
               this.textArr[6] = "O Elemento Água toma a forma de ataques de água. Estes podem ser paredes de água ou grandes jatos de água. A Água é muito mutável no que toca à modificação de forma que aumenta o fluxo de Chakra de um corpo e à sua Habilidade de Curar.";
               this.textArr[7] = "O Elemento Fogo toma a forma de ataques de fogo e chamas. Estes podem ser bolas de fogo ou atirar extensas chamas ou quaisquer ataques imbuídos em fogo. O Fogo é, tipicamente, um elemento de ofensiva especializada que aumenta os Ataques ofensivos.";
               this.textArr[8] = "O Elemento Terra toma a forma de ataques de terra e lama. A Terra pode modificar a dureza dos objetos, tornar algo duro como o aço ou mole com o barro. O Elemento Terra ajuda o corpo a aguentar ataques que aumentam os Pontos de Saúde.";
               this.textArr[9] = "O Elemento Relâmpago toma a forma de ataques de eletricidade e relâmpagos. Quando usado em conjunto com armas de metal o poder torna-se ampliado, o que aumenta o Golpe Crítico.";
               this.textArr[10] = "O Elemento Vento toma a forma de ataques de vento. Estes podem ser de enormes rajadas de vento ou prolongadas tempestades de vento. O Vento aumenta a capacidade do corpo reagir a ataques e a mover-se mais depressa, o que aumenta a Agilidade.";
               this.textArr[11] = "Que tipo de Ninjutsu queres aprender?";
               this.textArr[12] = "Miúdo1: HAHAHA! Sonhas ser um Hokage?";
               this.textArr[13] = "Miúdo2: Tu nem tens capacidade para seres um Genin!!";
               break;
            case AppData.ZH:
               this.textArr[0] = "[playername]! 很快就是忍者學堂考試了！幫你溫習一下基本知識吧。";
               this.textArr[1] = "忍者會用到各種武器跟道具。拿著這把苦無。用它練習普通攻擊。";
               this.textArr[2] = "忍術是忍者學習的基本技能。";
               this.textArr[3] = "當忍術處於冷卻階段，或CP不夠的時候，你都無法使用該忍術。";
               this.textArr[4] = "寡不敵眾的時候或是力有不逮的時候，你應該逃跑！";
               this.textArr[5] = "恭喜! 你已經通過終極考驗，現在你可以接受Ｃ級任務。";
               this.textArr[6] = "水系忍術：水可形成水壁進行防禦，也可以製成水彈攻擊敵人。同時，水能改變形狀，與自身融合，達到增加查克拉流量和強化身體癒合能力。";
               this.textArr[7] = "火系忍術：直接以火焰燃燒敵人或以本身的術附加火焰攻擊敵人。火是一個典型的攻擊系元素，有助增強自身攻擊能力。";
               this.textArr[8] = "土系忍術：能隨意改變土的硬度，能使泥土硬如鋼鐵，也使能土壤軟如水。土系忍術有助強化忍者的體力和防禦能力，減少受到傷害。";
               this.textArr[9] = "雷系忍術：透過金屬作為媒介，以電流貫穿人體進行攻擊。於任何攻擊附加雷電能量能夠有效提升暴擊機率。";
               this.textArr[10] = "風系忍術：以大氣的流動形成風暴攻擊敵人。借助風的力量能提升速度，使自己更有效躲開敵人攻擊，也能比敵人更快作出攻擊。";
               this.textArr[11] = "忍術分五個系，每個系都有其特性和強弱處，你要學哪一個的系的忍術？注意：忍者不能轉系，所以要小心選擇！";
               this.textArr[12] = "哈哈！連你也想成為長老？";
               this.textArr[13] = "";
               break;
            case AppData.CN:
               this.textArr[0] = "[playername]! 很快就是忍者学堂考试了！帮你温习一下基本知识吧。";
               this.textArr[1] = "忍者会用到各种武器跟道具。拿着这把苦无。用它练习普通攻击。";
               this.textArr[2] = "忍术，体术和幻术是忍者必学的三种术。我现在来教你忍术。";
               this.textArr[3] = "当忍术处於冷却阶段，或CP不够的时候，你都无法使用该忍术。";
               this.textArr[4] = "寡不敌众的时候或是力有不逮的时候，你应该逃跑！";
               this.textArr[5] = "恭喜! 你已經通過終極考驗，現在你可以接受Ｃ級任務。";
               this.textArr[6] = "水系忍术：水可形成水壁进行防御，也可以制成水弹攻击敌人。同时，水能改变形状，与自身融合，达到增加查克拉流量和强化身体愈合能力。";
               this.textArr[7] = "火系忍术：直接以火焰燃烧敌人或以本身的术附加火焰攻击敌人。火是一个典型的攻击系元素，有助增强自身攻击能力。";
               this.textArr[8] = "土系忍术：能随意改变土的硬度，能使泥土硬如钢铁，也使能土壤软如水。土系忍术有助强化忍者的体力和防御能力，减少受到伤害。";
               this.textArr[9] = "雷系忍术：透过金属作为媒介，以电流贯穿人体进行攻击。於任何攻击附加雷电能量能够有效提升暴击机率。";
               this.textArr[10] = "风系忍术：以大气的流动形成风暴攻击敌人。借助风的力量能提升速度，使自己更有效躲开敌人攻击，也能比敌人更快作出攻击。";
               this.textArr[11] = "忍术分五个系，每个系都有其特性和强弱处，你要学哪一个的系的忍术？注意：忍者不能转系，所以要小心选择！";
               this.textArr[12] = "哈哈！连你也想成为长老？";
               this.textArr[13] = "";
               break;
            case AppData.DE:
               this.textArr[0] = "[playername]! Morgen ist deine Abschlussprüfung. Wenn du die Prüfung bestehen willst, musst du zuerst die Grundlagen lernen.";
               this.textArr[1] = "Es gibt viele Arten von Waffen und Geräten die von Ninjas benutzt werden können. Hier! Nimm dieses Kunai! Verbessere deine Kampfkünste mit dieser Waffe.";
               this.textArr[2] = "Ninjutsu, Taijutsu und Genjutsu sind die ersten drei Arten von Jutsu, die ein Schüler wie du lernen kann. Während du deine Fähigkeiten verbesserst, kannst du neue Techniken erlernen.";
               this.textArr[3] = "Um eine Fähigkeit nutzen zu können, musst du einen entsprechend großen Vorrat an Chakra haben. Es ist gut, sein Chakra bei Möglichkeit immer wieder aufzuladen.";
               this.textArr[4] = "Manchmal musst fliehen wenn der Feind in Überzahl ist!";
               this.textArr[5] = "Herzlichen Glückwunsch! Du hast den Test der Akademie bestanden. Das hast du toll gemacht! Dies war deine Prüfung. Hiermit bist du zum Genin befördert.";
               this.textArr[6] = "Das Wasser Element bedient sich auf Wasser basierenden Angriffen. Dies können Mauern aus Wasser oder starke Wasserstrahlen sein. Wasser ist sehr vielfältig und kann den Chakrafluss und Heilfähigkeiten des Körpers verbessern.";
               this.textArr[7] = "Das Feuer Element manifestiert sich in Form von Feuer und Flammen Angriffen. Dies können Feuerbälle, Explosionen oder andere Angriffe in Verbindung mit Feuer sein. Feuer wird normalerweise als Talent gesehen, dass offensive Angriffe verstärkt.";
               this.textArr[8] = "Das Erd Element manifestiert sich in Erd und Schlamm Angriffen. Erde kann die Festigkeit von Objekten beeinflussen: manche werden hart wie Fels, andere flüssig wie Schlamm. Das Erd Element kann dem Körper durch zusätzliche Lebenspunkte helfen, mehr Angriffe auszuhalten.";
               this.textArr[9] = "Das Blitz Element manifestiert sich in Elektrischen und Blitz Angriffen. Wenn diese Angriffe mit metallischen Waffen kombiniert werden, wird die Schlagkraft verstärkt und die Wahrscheinlichkeit auf einen kritischen Treffer steigt.";
               this.textArr[10] = "Das Wind Element manifestiert sich in Angriffen mit Wind. Dies können riesige Windhosen oder gezielte Windstöße sein. Wind ermöglicht eine schnelle Reaktion und erhöht die Beweglichkeit.";
               this.textArr[11] = "Welche Art von Ninjutsu möchtest du lernen?";
               this.textArr[12] = "Kind 1: HAHAHAHA! Du träumst davon, Hokage zu sein?";
               this.textArr[13] = "Kind 2: Du kannst nicht mal Genin sein!!!";
               break;
            case AppData.ES:
               this.textArr[0] = " [playername] Mañana sera tu examen final en la Academia.  Primero necesitas aprender lo basico si quieres pasar el examen.";
               this.textArr[1] = "Hay muchos tipos de armas y herramientas usados por los Ninjas.  Aqui tienes un Kunai!  Practica algunos ataques con esta arma.";
               this.textArr[2] = "Ninjutsu es la habilidad esencial para un ninja novato para aprender.";
               this.textArr[3] = "Para poder usar una Habilidad necesitas tener suficiente nivel de Chakra. Es importante recargar tu Chakra en todo momento.";
               this.textArr[4] = "Algunas veces tendras que huir cuando tus enemigos sean muy superiores a ti.";
               this.textArr[5] = "Felicitaciones, lo has hecho muy bien!   Ese fue de hecho tu Examen final de la Academia.  Has sido promovido a Genin!!";
               this.textArr[6] = "Agua como elemento base de los ataques.  Estos pueden ser en forma de muros o impresionantes chorros de agua. Este elemento puede ser muy variado en cuanto a su forma y ayuda igualmente a incrementar el nivel Chakra y de Energia.";
               this.textArr[7] = "Elemento Fuego utiliza flamas para los ataques. En forma de bolas de fuego, grandes llamaradas o cualquier tecnica relacionada con este elemento. El fuego esta normalmente orientado a la ofensiva que a su vez ayuda a incrementar esta habilidad.";
               this.textArr[8] = "La Tierra usa el fango y rocas para materializar los ataques. Este elemento puede cambiar la dureza de los objetos, convierte el metal en algo tan suave como la arcilla.  Ayuda a resistir los ataques e incrementar los puntos de Energia.";
               this.textArr[9] = "Electricidad y rayos de Chakra son la base de los ataques de este elemento. Cuando es usado en conjunto con armas metalicas aumenta su poder e incrementa la posibilidad de ataques criticos. Aunque una mayor cantidad de chakra sera necesaria para efectuarlos.";
               this.textArr[10] = "Concentra el poder del viento para atacar. Materializa ataques en forma de rafagas de viento o fuertes tormentas.  Este elemento incrementa la agilidad mejorando la velocidad de reaccion al ser atacado.";
               this.textArr[11] = "Cual Ninjutsu quieres aprender?";
               this.textArr[12] = "Kid1:  JAJAJAJA!  Sueñas con ser un Hokage?";
               this.textArr[13] = "";
               break;
            default:
               this.textArr[0] = "[playername]! You will need to take your final ninja exam soon. Let’s see what you’ve learnt while you were here.";
               this.textArr[1] = "There are many different kinds of tools and weapons used by Ninjas.Here! Take this Kunai! Practice your normal attack using this weapon.";
               this.textArr[2] = "Ninjutsu is the essential skill for a rookie ninja to learn.";
               this.textArr[3] = "Chakra is the energy source for all Jutsu’s. You must be aware and master your Chakra flow in order to fight well.";
               this.textArr[4] = "Sometimes you should run when enemies outnumber you!";
               this.textArr[5] = "Congratulations! You just passed the final exam and you are ready to take on Rank C missions.";
               this.textArr[6] = "Water element ninjas are able use Chakra to manipulate water vapors in their surrounding environment to form attacks or defensive moves. They are especially skilled in the control of Chakra and Healing.";
               this.textArr[7] = "Fire element ninjas are capable of creating heat energy using Chakra to deal massive damage to their opponents. In general, fire is the most destructive of all five elements, however, fire users are less skilled in defensive moves.";
               this.textArr[8] = "Earth element ninjas are able to change the form and characteristics of soil using Chakra. Earth ninjas are skilled in defensive skills and are more capable of sustaining heavy damage.";
               this.textArr[9] = "Lightning element ninjas can use Chakra to manipulate the charge of particles in the surrounding air to generate static electricity. Although lightning attacks are normally less devastating than fire attacks, if the circumstances are right, they can deliver a more powerful blow surpassing fire elements.";
               this.textArr[10] = "Wind element ninjas are extremely sensitive to the sudden changes in the surrounding air pressure and can use Chakra to create razor sharp wind attacks. Wind ninjas can often sense and dodge opponent’s attacks with blinding speed.";
               this.textArr[11] = "What element user are you?";
               this.textArr[12] = "Kid1: HAHAHA! You dream to be a Hokage?";
               this.textArr[13] = "Kid2:You don\'t even qualified to be a Genin!! ";
         }
      }
   }
}

