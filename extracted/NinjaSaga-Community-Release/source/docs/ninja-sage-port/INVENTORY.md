# Ninja Sage → 3.3 port

Everything Ninja Sage has that the 3.3 client lacks comes into the one Genjutsu server.
Sources: the Ninja Sage client (`Custom Client/NS Custom Client V1`) and its data
(`Database/Laragon/ninjasage/public/game_data/56`) in the old repo.

## How items are ported

| Step | Tool | Output |
|---|---|---|
| Find what 3.3 lacks (by name, then by art) | `tools/ninjasage/diff-items.mjs` | `tools/ninjasage/out/new-items.json` |
| Convert the SWFs (adds the AS3 classes 3.3 looks up) | `tools/ninjasage/swf_convert.py` | — |
| Port art + data | `tools/ninjasage/port_items.py` | `client/ns-port/swf/items/*.swf`, `client/ns-port/data/items.json`, `server/storage/app/gamedata/ns/*.json` |
| Effects (Ninja Sage name → 3.3 type) | `tools/ninjasage/effects.py` | `tools/ninjasage/out/deferred-effects.json` |
| Client build | `tools/client-build/build.mjs` | `client/ns-port` is a source root; the data goes into `code_library.swf` as the AMF3 class `gj_ns_items`, merged by `Panel.gjMergeItems` (hook at `DataParser.parseSystemData`) |
| Server | `App\Game\Support\GameData` | merges `gamedata/ns/<set>.json` into the 3.3 data |

Ids: Ninja Sage number + 20000 (sets and hair: 20000 + n·2 + gender). Files: `wpn_2NNNN`,
`back_2NNNN`, `acsy_2NNNN`, `set_2NNNN_G`, `hair_2NNNN_G`. Never clash with 3.3.

Re-run after changing a mapping: `python tools/ninjasage/port_items.py --categories set,hair,wpn,back,accessory`,
then the client build.

## Status (2026-10-19)

| Kind | New in Ninja Sage | Ported | Waiting |
|---|---|---|---|
| Clothing sets | 1504 (752 × 2 genders) | 1504 | — |
| Hair | 1007 | 1007 | — |
| Weapons | 660 | 660 | — |
| Back items | 520 | 520 | — |
| Accessories | 141 | 141 | — |
| Jutsu (elements, taijutsu, genjutsu) | 492 | 490 | — (skill_2150, skill_2254 are Ninja Sage "na" skills: no effect data, unusable there too) |
| Bloodline / senjutsu jutsu | 109 | — | separate systems |
| Pets | 144 (89 are 3.3's own) | 53 | 2 (no SWF in the client files) |
| Enemies | 371 (236 use 3.3's art) | 133 | 2 (no attacks in the data) |
| Items / essentials | 282 | — | 238 are event materials (with their events); 37 consumables match 3.3 ones |

Ninja Sage battle effects run with Ninja Sage's own rules (BattleProcessor gjNs* in the client and
the PvP engine; tools/pvp/test-ns-engine.mjs). Sources the tools read: sources/ninja-sage (data and
client SWFs), sources/decompiled (3.3 and Ninja Sage scripts).

Checked in the real client: inventory icons, wearing, Gear preview, mission room, battle
(idle, attack, effects), server-side equip and mission result.

2026-10-19: more Ninja Sage effect names mapped to the 3.3 type that does the same (blaze, burningX,
instant_reduce_hp, reduceCP, reduce_hp_cp, negate, dismantle, sleep, chill, energize, attention,
serene_mind, hpcp_up; buffs 3.3 reads from the buff list allowed as self extras): +38 jutsu. Weapons:
frostbite / blaze → burning, hemorrhage / demonic_curse → poison by % (Ninja Sage runs all of them
as "lose x% of max HP every turn"; hemorrhage only on a critical hit there): +10 weapons.
Pictures: item parts saved under another name (Grimoire "accessories", Sakura Pink Lantern
"back_item", Fiery Kong Crest "accessory_112") now stand in for the missing part (swf_convert).

"Waiting" items are converted already; their data stays out until the battle code
(client and `pvp-server/engine`) runs their effects. Most needed: CP every turn on weapons 11,
fixed max HP on accessories 10, weaken 12, darkness 6, power_up_by_hp 6, attribute_change 6,
frostbite 5, chaos/stun/weaken on the attacker 13, ignore_block_damage 5.
Near-equivalents already used: block → `weapon_full_guard` / `backitem_guard`, numb → `dodge_reduction`,
HP lost per turn → `defender_poison` (%) / `burn_fix_num` (fixed), slow → `reduce_agility`.

Prices: tokens → crystal, gold → gold. Rarity: token items 5, gold items 1, rewards 6.
`vendor` only for items Ninja Sage sold; everything else is for events, packages, gacha, seasons.
Admin → Classic server (3.3) → Item Catalog lists every item (3.3 + Ninja Sage) with its reward id
(copy button) for gift codes, package bonus items and events.

## Jutsu

`tools/ninjasage/port_skills.py` + `skill_convert.py`. Ninja Sage plays a skill clip and adds frame
scripts at run time from `anims` (hit frames, flying objects, shadow clones, full-screen effect);
the converter generates the 3.3 class `Skill_<id>` extending `ninjasage.base.SkillBase` with the
same calls compiled in (`stop`, `onAttackHit`, `playFlyingObject`, `initShandowCharacter`,
`onActionFinish`), and carries 3.3's compiled SkillBase (from skill_01.swf) so it never depends on
load order. Data: NS type 1–5 elements, 6 taijutsu, 7 genjutsu; `meele_N`/`range_N` → posType,
`startpos` → range3; target Single/Self/All → 0/1/2; hashes as `Character.handleAgsinstSkillMemHack`.
Effects: `effects.py` SKILL (read off 551 same-name jutsu), one 3.3 effect per skill or a 3.3
combined type for two (`SKILL_COMBINED`, e.g. bleeding + stun → `bleeding_stun`).
Several effects: `processDamage` runs its effect switch for the skill's effect and then for each
`gj_effects` entry on the target (own chance), `_loc2_.effect` pointing at the effect being applied
and restored after (patch in BattleProcessor; `tools/ninjasage/battle-types.json` lists the types
that switch handles). 91 skills use it; `tools/pvp/test-ns-skills.mjs` checks one in a live battle.
Self effects (`target: self` in gj_effects) are added by `hitTarget` (`gjSelfExtraEffects`) to the
action's attacker buffs — the list 3.3 items already use for dodge / damage / protection /
critical buffs — plus `heal` (x% HP), `gj_heal_fix` (x HP) and `gj_purify` (clears own debuffs).
3.3 heal skills keep the HP in the skill's damage, so a flat Ninja Sage heal goes there.
Choice of the skill's own effect: one only 3.3's code applies (e.g. disorient), the rest as extras;
no 3.3-carried effect at all → empty effect, everything in gj_effects.
Checked in game: Aetheric Gravitation Sphere (damage, melee, full animation), Jingle Bell (stun 2
turns), Chakra Bullet (HP % + bleeding), Faith Praying (self heal + purify + damage buff); PvP test
covers a target-effect and a self-buff skill. Icons: 3.3 loads jutsu icons from
`library/icons/skill_icon_<A>-<B>.swf` (class `skill_<id>`); `tools/ninjasage/skill_icons.py` writes
those libraries for the ported jutsu, each class loading the icon of the jutsu's own SWF
(`ninjasaga.Item` lives in ninja_saga.swf too and that copy wins, so code_library hooks on it do
not run). Waiting 116: Ninja Sage-only effects (blaze,
embrace, chill, kekkai, senju mark, shukaku blessing, lock, suffocate, cosmic flame, …).

## Pets

`tools/ninjasage/port_pets.py`. A Ninja Sage pet SWF already has 3.3's shape (pet clip with
standby / attack_01..06 / dodge / hit / dead, Skill_0..5, icon, PetStaticFullBody); the converter
adds class `Pet_<id>` extending `ninjasaga.base.PetBase` with the frame scripts (hit frames from
"anims", finish at each animation's end) and `setPetAttributes()`, the data-driven path 107 of
3.3's own pets use, and carries pet_109.swf's compiled PetBase. Data: 3.3 "skill" lists (level,
damageBonus = dmg - 1, cooldown, master / self targets, one effect mapped by `PET_FX` to the pet
effect types 3.3's pets use, durations +1). Ids from 20001 (`pet_ids.json`), `ns/pets.json`,
`ns/pet_skills.json`, client `items.json` "pet" (Panel.gjMergeItems). PvP engine pets come from
`tools/battle-port/pets.mjs` after the client build (it now takes the data-driven PetBase, so the
engine knows every data pet's jutsu, 3.3's included). Checked in game: Pets panel, model, jutsu
levels, a mission battle with the pet acting; pvp tests. Offered by the Daily Gacha (grand) and
the weekly Special Deals.

## Enemies

`tools/ninjasage/port_enemies.py` (+ `templates/Enemy.as`). Ninja Sage enemies whose art 3.3
lacks (135: Frozen, Pigun, Blood, Shiro... mostly level 80–110 content). The clip becomes class
`Ene_<id>` compiled by FFDec from the AI of 3.3's data-driven Ene_341 (priorities, cooldowns,
threat targets) with this clip's frame scripts; EnemyBase comes from ene_341.swf. Data in 3.3's
level-scaled form (HP/CP/damage x + y·L² + z·L, L = the player's level): every enemy fits any
level. Jutsu from the Ninja Sage attacks (priority by cooldown, effects mapped by `FX`, amounts
and turns capped to 3.3's scale), materials of 3.3's top Hunting House bosses. Files without an
`icon` get one made of their hunting picture. Ids from 20001 (`enemy_ids.json`), `ns/enemies.json`,
client `items.json` "enemy" (merged into the boss data).
In the game: Hunting House zone 5 brings the next Ninja Sage boss every other day (88 have the
hunting picture; `HuntingService::nsBosses`). Checked: map, boss card, battle (jutsu, buffs,
debuffs), reward; `test-hunting.mjs`.
Fixed on the way: 3.3 bosses without the Hunting House picture names (Choco boss ene_265:
`icon_for_huntingHouse`; Kyunoki / Tootetsu / Kyotaro: none) now show (patched HuntingHouse2
`gjBossArt`), and the panel's event-boss slot runs by itself every weekend (`hunting_special`,
a different boss each week from `game.hunting.special_bosses`).

## Systems ported

- **Special Deals** (`offer.deals`, weekly): own window in the client (Panel.as `gjDeals*`, opened
  from the bottom-menu Deals button or its side button), `GjDeals.getDeals` / `GjDeals.buy`
  (`app/Game/Support/Deals.php`, `Services/DealsService.php`). With nothing set in the admin the
  deals make themselves each week from the Ninja Sage pools (2 costumes + matching hair, weapon,
  back item, accessory, jutsu; season / clan / crew rewards never). Admin → Events → Special Deals
  overrides them. Emblem price −20 %, per-account limits. Checked in game: list, icons, countdown,
  purchase, reward popup, tokens, "Owned"; `tools/amf/test-deals.mjs`.

- **Server-drawn windows (GjUi)**: Ninja Sage systems the 3.3 client has no panel for are written
  only on the server (`app/Game/Ui/Panels/*`, `config/gjui.php`); the client draws them
  (Panel.as `gjUi*`: title, countdown, tabs, cards with reward icons, buttons, pages) and sends
  button presses back (`GjUi.open` / `GjUi.act`, hashed). Icons come from the game's own
  `Toolkit.getDisplayData`, so every reward id draws like in the reward popups.
- **Events window**: bottom-menu "Events" (replaced the Deals button): Special Deals first, then
  every server-drawn window and every running calendar event with a side button (opens it);
  red dot while a gift / free spin / raffle waits (`extraData.gj_events`).
- **Welcome Login**: new accounts, a gift on each of the first 7 login days (day 7 a costume).
- **Daily Gacha** (`gj.gacha`): 60 / 120 / 300 tokens for 1 / 3 / 6 spins (Emblem 54 / 108 / 270; Ninja Sage's 1:2:5 since 2026-11-29), free spins daily (1, Emblem 2), prize pool
  rotating weekly by itself (grand: costume + hair, jutsu; rare: weapons, back, accessories),
  owned prizes never drop, weekly spin bonuses, Lucky Ninjas feed.
- **Giveaway Center** (`gj.giveaway`): three free raffles a week with rotating prizes, Emblem
  2 tickets; `giveaway:draw` (every 5 min) draws finished weeks once and mails the prizes.
- **Exotic Packages** (`gj.exotic`): 3 theme packages a week (costume + hair + weapon / back /
  accessory of one theme, found by name: `NsPools::themedPackages`, 47 themes), ~30% under the
  pieces, Emblem 20% off, once per account.
- **Jutsu Market** (`gj.market`, Ninja Sage LimitedStore): 3 jutsu a day picked for each ninja
  (usable at its level, not known yet), refresh free once a day then 50 tokens.
- **Seasonal gachas** (Ninja Sage ChristmasGacha / HalloweenGacha): Daily Gacha with a theme and
  its own calendar row — Halloween (Oct 1–Nov 7), Christmas (Dec 1–Jan 6), Summer (Jun 15–Aug 31),
  Valentine (Feb 1–21), Easter (±10 days); themed items first, news posted on start.
- **Mission Spin** (Ninja Sage SpinMission, adapted: 3.3 has only 5 grade-S missions): every 3
  missions won today give a spin (max 5, Emblem 8); gold / xp scale with level.
- 3.3 already covers ScrollOfWisdom (`learnFullSkillSet`), ResetSenjutsu, SpecialClassChange;
  the Exotic Packages rotation covers the set packages (AncientRuins, DesertDweller, Necromancer,
  Mechbuser, TearsOfKingdom, SpiritOfOrient, ...) and the Events window covers EventMenu.
- **Season events** (Ninja Sage ChristmasMenu, HalloweenMenu, FeastOfGratitude, Summer,
  Independence, ConfrontingDeath, YinYang, MonsterHunter...: `SeasonEvent`, `gjui.events`): ten a
  year by the calendar (`gj.ev_*`, news posted on start) — Lucky Gods (Jan), Chocolate Thieves
  (Feb), Kaiju Rampage (Mar), Yin & Yang (Apr), Confronting Death (Jun), Summer Beach Invasion
  (Jul), Independence Festival (Aug), Night of the Pumpkin King (Oct–Nov), Feast of Gratitude
  (Nov), Frozen Christmas (Dec). Three battles (one enemy, two, the event villain) of the Ninja
  Sage enemies of the theme, chosen per run; Hearts (5, Emblem 8, one back every 30 min, refill
  30 tokens); Event Points (10 / 20 / 35, Emblem +20%); prizes at 100–2500 points (themed weapon,
  back item, costume, jutsu, pet), an Event Shop and Event Jutsu (3 themed jutsu for 1490 / 1190
  tokens, Ninja Sage's event training shops). The window starts the battle itself
  (`battle` in the GjUi reply: enemies, Hunting House background); the result goes through
  `EventBattles` / `ItemDAO.getBossReward`. Checked in game; `tools/amf/test-season.mjs`.
- **Arena League** (Ninja Sage ArenaLeague / ArenaRewards / PvpLeaderboard; `ArenaLeague` support +
  panel, `game.pvp.league`): six leagues by season rating (Bronze 0 → Master 1200), rewards per
  league (Ninja Sage weapon / back / costume for the top leagues, new each season) and extras for
  ranks 1–10. `pvp:season` (hourly) freezes an ended season (`pvp_season_results`, news "fair check
  running"), mails the rewards 24 h later in one transaction (news "rewards sent"); 5 rated battles
  needed. Window: Leagues, Top 10, Last Season. `tools/amf/test-league.mjs`.
- Checked in game: Events, Welcome claim, gacha free spin + reward popup, bonus tab, raffle join,
  opening Halloween from Events; `tools/amf/test-gjui.mjs`.

## Missing systems (audit 2026-11-02)

Every system must fully work; nothing is hidden. A 3.3 button whose panel SWF is not in the build
shows "This feature is not available yet." (Panel.show; Panel.AVAILABLE = the build's swf/panels).
First source: our own Ninja Sage files (art `sources/ninja-sage/client/swfpanels` + NinjaSage.swf,
code `sources/decompiled/nsclient`); only what Ninja Sage lacks is researched online or rebuilt.

| # | System | Opened from | Port / build from | Status |
|---|---|---|---|---|
| 1 | Same-job redirects: jounin_exam, recruit_friends, mission, visit_friend | Jounin exam button; Recruit Friends in Mission Room and exam panels | 3.3 jouninPanel_exam, recruit_friends_2, mission_2, visit_friend_2 | done (Panel.GJ_PANEL_ALIAS) |
| 2 | Arena below Lv 5 (arena_coming_soon) | Arena | message: the Arena opens at Lv 5 | done |
| 3 | Pet Villa (pet_hotel) | Pet Centre, pet screen | NS PetVilla (+ PetTraining) | done: gj/ns/PetVilla.swf (tools/ninjasage/core_panels.py), Panel.gjNsPetVilla, GjUi "petvilla"; tested in game. Also fixed: the Pet Shop could not sell any pet (bare id) |
| 4 | Pet Combine (Popup_Easter_2014_PetCombo) | Pet Centre | NS PetCombination | done: gj/ns/PetCombination.swf (ns-panels.mjs), Panel.gjNsPetCombo, GjUi "petcombo" on 3.3 dragon data (Lv20 + 100 MP, gold per tier, 50% or 80% with the 500-token boost, failure halves MP); reward list = NS DragonHuntReward with every 3.3 dragon; tested in game |
| 5 | Blacksmith | "Go to Blacksmith" popups | NS Blacksmith | done: 3.3's own Blacksmith House (magatama or tokens upgrade a weapon; 3.3 replaced it with the Material House) on NS Blacksmith: gj/ns/Blacksmith.swf (core_panels.py), Panel.gjNsBlacksmith (Panel.show "blacksmith" + a Blacksmith House button in the Materials Market), GjUi "blacksmith", 64 recipes in gamedata ns/blacksmith.json (tools/ninjasage/port_blacksmith.py, NS client data); magatama = 3.3 materials item904-909, dropped in the Eudemon Garden by room rank; tested in game |
| 6 | Material Exchange (popup_material_exchange) | Hunting House, Material House | research | done (nothing to port): it was 3.3's "Form Materials" window, a time-limited exchange of the old Level 1-5 Magatama for materials when 3.3 shut the Magatama system (LanguageEN 1658/1661). The final client cannot reach it (the menu's ExchangePanelBtn has no listener and sits under Dragon Hunt; MaterialHouse.gotoMaterialExchange is never called), nothing in this game hands out Level Magatama, and Ninja Sage's Material Market is the Materials Market we have. The magatama materials it made (item904-909) now feed the Blacksmith House (row 5) |
| 7 | Market: Apply Trade, Trading List, Your Trading | Market building (Lv 10+) | not in NS: research + rebuild | done: one Market screen on 3.3's own Shop art (gj/ns/MarketShop.swf, core_panels.py --from shop_new.swf), Panel.gjMarket (Panel_apply_trade = Sell, Panel_trading_list = Buy, Panel_your_trading = Sell with own items), GjUi "trade" (App\Game\Ui\Panels\Market; "market" stays the Limited Store). Clan Tournament gear S36 to S60 for Market Coin; the item leaves the bag when listed; row locks; 10% fee rounded up; banned sellers hidden; same-device trades blocked; unsold items back by mail (automation "market"); admin Classic server > Market (Take off); Site Settings, Game: Market. Clan seasons give that gear (ClanSeason::gearFor). Tested in game |
| 8 | Token Bank + MCoin (Panel_tokenBank, Popup_tutorialbank) | Market, M bar "+", Kage / Children's Day skill packages | not in NS: research + rebuild | done: the Market screen's Bank box (1 token = 1 Market Coin both ways), M bar = Market Coin (extraData MCoin/totalMCoin); Panel_tokenBank opens it. Popup_tutorialbank is only shown when extraData.bank_system_tutorial is set, which this server never sends. Tested in game |
| 9 | Crew: tutorial, village, hall, create, battle, minigame, Crew Shop | Crew building (Lv 40+), Shop menu | NS CrewVillage, CrewHall, CrewCreate, CrewBattle, CrewMiniGame, CrewShop | done: NS's six screens on the Crew building (Panel.gjCw*, GjUi "crew", App\Game\Crew; docs/ninja-sage-port/CREW.md): 28-day seasons (preparation, Phase 1 boss battles, Phase 2 castle war, results), castle rewards, token pool and merit by mail, Crew Shop for merit, mini game; the 2015 tutorial popup is not needed (NS's screens explain themselves, the Hall's "?" shows the rules); admin Classic server > Crews and Crew seasons, Site Settings > Crew war. Also fixed for every ported NS enemy: NS's own AI (Enemy.gjNsAction). Tested in game |
| 10 | Arena: PvP Timetable, PvP Garden, Challenge Friend 2 | Arena menu / panel | research | done (nothing to port; Arena fixes): the PvP Timetable was 3.3's "PvP (Pre-Beta Test) Time Table" (LanguageEN 1730, 1734: open and maintenance days of the beta); when PvP opened for good 3.3 moved the Arena's timetableBtn above the stage (userInfoPanel y -101) and MapBase.loadPvpTimetable is never called; our Arena is open all day. PvP Garden: buttonPvpGarden also sits above the stage (y -100) and no text, art or data for it exists in any 3.3 source (pvp_garden.swf is in no archive). Challenge Friend 2 only opens with the Renren platform flag (FeatureControl PANEL_CHALLENGE_FD_2); this build opens challenge_friend (FD_1): tested, a friendly match starts. Fixed: the Arena's win rate showed "NaN%" before a first match (Panel.gjPanelShown) and its bottom line spoke of the beta reset (language 1733 through the build's string map, which now also covers swf/language) |
| 11 | Clan: reward v2 popup, 2014 tutorial, new clan village | clan popups, Clan Shop, after clan boss battles | NS ClanVillage / ClanHall / ClanShop / ClanWarLeaderboard | done (nothing to port): clan_rewardv2 only opens from the Claim Reward button of a type 2 "clan reward" mail (Popup.initMailAction), and this server sends every reward, clan seasons included, as a type 9 rewards mail claimed in the mail box. Popup_Clan_2014_Tutorial was 3.3's promotion of its 2014 clan system, shown only when the server sends extraData.new_clan_promote.ad_page_max (ClanShopPanel.onShowClan); the clan system is in the game, so no promotion pages. newclan_village is 3.3's 2015 Crew village (newclan_village / newclan_map / Newclan_Mini_game, CrewWar.finishLandHunt): Battle opens it only when isNewClanWar is set, which only that missing map did; the Crew is Ninja Sage's screens now (row 9) |
| 12 | Popups: expired item, invite reward, trial emblem | login and item flows | NS TrialEmblem; research | done: popup_expired_item (ExpiryItemPopupPanel) shows when the server reports expired items (expiry_data) or one in current_expiry_arr runs out; this server sells no time-limited gear (3.3's rentals with expiry_hour, the 3 and 7 day weapons and back items and the 14 and 30 day tailed beasts, are in no shop), so nothing expires. Fixed on the way: the shop read the battle pills' expiry_day (their effect length in turns: Fire Gan duration 21, "20 turns") as days, so Fire Gan and the other pills bought with tokens vanished after 11 to 21 days (ShopService::expiry, ShopExpiryTest, migration 2026_11_08_000200 clears the old end dates). invitFrdReward: the map's inviteFriendBtn needs FEATURE_INVITE_INSTANT_REWRAD, which 3.3's FeatureControl never turns on; invites pay out in the Friendship Kunai shop (Invite Friends). popup_trial_emblem: shown when the server sends trial_emblem_expire_time (a trial emblem ending within 7 days) or claim_fowte (a free one week trial to claim); its side slot TrialEmblemBtn carries calendar events here. Since 2026-11-13 (the owner's call) every account can take a free Ninja Emblem once (7 days, Site Settings) from this popup at game start: App\Support\EmblemTrial, SpecialReward.claimTrialEmblem, reminder in the last 2 days, a mail when it ends; its daily tokens and the one-time scroll stay for the bought Emblem, nothing is deleted at the end. The popup's class and art are in the shell (TrialEmblemPanel, patched texts); the build adds a stand-in popup_trial_emblem.swf. |
| 13 | Calendar event extras: Halloween 2016 story, Mother's Day 2016 skill package, Soccer Fever 2018 pet / package | those event screens | research | done. Halloween 2016 story: 3.3's story_panel.swf is in no archive (the Wayback Machine has none either), and the art of Halloween_battle_2016 has no Story or Hints button although its code wires them up; both are drawn beside Material Market (Panel.gjPanelButtons, patches/Halloween_battle_2016). The story plays on Panel.gjStory with the data library's own lines (StoryDataEN HalloWeen2016Story_1, the 2013 story told again): scene bg 21 = the event's Halloween village (gj/story/bg_21.jpg, tools/ninjasage/story_art.py), Hokage Yudai = 3.3's own story portrait (class npc_1 of ninja_saga.swf), Pumpkin Man and Hallogirl = Halloween 2013's Mr. Pumpkin and Witch (StaticFullBody of ene_474 / ene_476); the one talking stands in front, the other in the shade; Continue, Skip, Battle on the last line. The Hints text named "Blue Candy" for the Silver Pumpkin Treats (build string map). Mother's Day 2016 and Soccer Fever 2018 packages: their popup SWFs are in no archive; sold in the GjUi window over the event screen (Panel.gjUiOver, server App\Game\Ui\Panels\EventPackages, config packages.windows). Mother's Day: the Matriarchal kinjutsu, Solicitude > Kindness and Caress > Tolerance (+ Childhood Memories), Tolerance at its 2016 price of 4,799 / 3,119 tokens in all; a jutsu needs its level. Soccer: the package menu soccerfever_mainmenu_2018 is a calendar entry of its own (offer.soccer_packages, the Soccer Fever dates); Pet Package = Striker Wolf (the wolf on its button), Ninja Package = 2018 NS Football Team Jersey (the red jersey on its button) and 2018 Argentina for gold. Tested in game |
| 14 | Ninja Sage features: Encyclopedia (+ enemies, items, NPC, pets, jutsu, effects), Ambush, ArenaPreset, ArenaStatistic, SMissionMap, RedeemTicket, TailedBeast, DailyRoulette, DailyScratch, Friendship Shop, Anniversary extras, WMG minigame | Ninja Sage screens | NS | done (2026-11-09), tested in game: **Encyclopedia** (Event Menu > Main Features; NS's six screens: Items with the outfit preview, Skills with the jutsu preview, NPCs, Pets, Enemies with a practice battle of up to three enemies that pays and counts nothing, Effects; GjUi "encyclopedia", gamedata ns/encyclopedia.json by tools/ninjasage/port_encyclopedia.py; nameless placeholders of the data library such as wpn_695 are left out). **Redeem Ticket** (Event Menu > Main Features, NS RedeemTicket; every 5,000 tokens bought in the Store or from a reseller give a ticket, users.redeem_tickets; 14 rewards, the Tailed Beast of the week with NS's pet words, a Dragon Ball colour for 2 tickets; its "NINJA SAGE" ticket logo is Genjutsu's, ns-panels.mjs LOGOS). **Ambush + SMissionMap**: NS took both from 3.3, which has them: the Lv 80 Grade S map (Mission Room > Grade S, Panel_80level_mission_map, SLevelMissionService: energy, Ramen, five stages; stage 3 is the ambush run with its engagements); its stage picture carried a baked-in "NINJA SAGA" logo, now Genjutsu's (tools/client-build/brand/bitmap_logos.py). **DailyScratch**: 3.3's Lucky Scratch Card (ScratchService, free cards found after battles, 3 a day). **DailyRoulette**: 3.3's Daily Lucky Spin. **Friendship Shop**: 3.3's Friendship Kunai shop. **TailedBeast**: 3.3's popup_tail_pet (Event Menu, calendar). **Arena Statistic** (Event Menu > Main Features with NS's Arena village "Profile" art; NS ArenaStatistic, GjUi "arenastat"): this season's and every season's Arena battles, Quick Matches where NS counts attacks and Tournaments where it counts defences (the art's words: ns-panels.mjs TEXTS, the main screen's win rate fields widened by ns-texts.py {text, width}), the detail popup with both tabs, season search, performance grade; the ninja's head fitted into the round frame (Panel.gjNsCircleHead). **Arena Preset** (Event Menu > Main Features, NS's "Preset" art; NS ArenaPreset, GjUi "arenapreset", classic table character_presets): four presets of gear, jutsu and pet; NS's Edit is "Save" here (keeps what the ninja has on), Use puts the gear on the Gear menu's way (saved by CharacterDAO.equipCharacter, which checks every piece) and the pet the Pets menu's way (CharacterDAO.activatePet / deactivatePet; a pet in training stays), the worn preset shows "Used", the row's tooltip lists the pieces; NS's hair and colours stay out (3.3 sells hair changes). Fixed on the way: item icons drawn small in a corner on every NS screen (gjUiIcon, gjEncyIcon fitted icons by bounds, which count the art 3.3 hides under an icon's mask; now by the pixels that show, gjVisibleBounds); Event Menu cards of our own pictures took the size of the NS icon the page before left in their slot (now a fixed box, about half the card); the client build's FFDec placeholder loop never settled with many faulty positions (build.mjs now puts one placeholder a round, first position first). **Anniversary extras + WMG minigame** (NS anniv2025 / wmg2025 data; NS's own anniversary menu, bag screen and minigames are in no file we have, nor on the web): extra planks on the borrowed Feast menu, drawn from its own planks with our words (Panel.gjNsSeasonExtras / gjNsPlank; config gjui.events.<key>.extras). Anniversary: the Lucky Gods drop their treasures (NS materials 2166-2172 ported as items22166-22172; ns bosses[].drops, shown on the boss page), **Fukubukuro** = GjUi window over the menu (App\Game\Ui\Panels\Fukubukuro: NS's 11 red/brown/grey/gold/rainbow bags, treasures in, four rewards out; NS's Rainbow Scroll rewards are Ninja Essence like every NS material), **Set Package** = packages.windows pkg_anniversary (Samurai Armor + Hannya Mask for 2,000,000 gold; Advanced Samurai Armor + Demon Emperor Mask + Sengoku Flag + Samurai Dragon Fan + Inari Fox for 4,499 tokens, NS's prices), **Wishing Tree** = 3.3's Panel_Sixth_Anniversary_2015_wishing_tree out all through the festival with NS's anniversary prizes (play.wishing_tree.anniversary_prizes; owned once-kept gear is not drawn; its Reward List shows them: extraData.wishing_tree_rewards, class patch patches/Panel_Sixth_Anniversary_2015_wishing_tree), **Minigame** = Pet Frenzy (NS's minigame) with the event's minigame Hearts, rank rewards in anniversary gacha coins + Ninja Essence, played on the Lucky Gods' own NS battle background instead of Pet Frenzy's Christmas snow (minigame.bg). World Master Games: the Minigame plank, rank rewards in Event Points (no season gacha) + Ninja Essence, on its bosses' arena background. Asset note for row 15: the Azure Dragon Blade's animated icon (wpn_1277) stays blank in item cells |
| 15 | Asset audit: every mission, enemy, item and map in the game data has its SWF | whole game | audit tool + the client build | done (2026-11-11), tested in game with builds 14 to 17: `tools/assets/audit.mjs` checks the BUILT client against the game data (every weapon, back item, accessory, costume, hair, jutsu and its icon, pet, enemy, NPC, item icon, mission and its enemies, background, village map, every reward id of the server config and the Ninja Sage data, every panel the server opens, every "gj/..." path of the patched code; a file must also hold the classes the client asks it for): 0 open findings, 35 explained ones no player can meet (19 nameless placeholders of the data library, 8 entries with no file in any source, left out of the lists by Encyclopedia::HIDDEN, 6 currency items of old events that nothing gives or shows, 2 accessories that are an icon only). Filled by the build: icons of 11 pets (`tools/client-build/pet-icons.mjs`), 27 item icons whose picture sat only in library.swf or under another class name (`item_icons.py`), 491 Ninja Sage jutsu icons (`tools/ninjasage/skill_icons.py`). **Baked logos**: `brand/scan_bitmap_logos.py` finds the NINJA SAGA and NINJA SAGE logos inside pictures (bitmaps) of every SWF, `brand/bitmap_logos.py` takes each out and paints the Genjutsu logo (72 pictures, 86 logos; the list is brand/bitmap-logos.json, the pictures client/gj/brand/baked); the scan of the built client (`--live`) finds none left. **The Azure Dragon Blade's blank icon** (row 14's note) was no art fault: the 3.3 client reads extraData.activeEnemy unchecked in the tooltip of every entry with an "extra effect" against event enemies (246 entries: 220 back items, 13 weapons, 5 accessories, 5 jutsu, 3 items), the server did not send it, so those tooltips threw and screens that draw through Item.getDisplayData left the cell empty; the server now sends the event enemies that can be met (App\Game\Support\ActiveEnemies: bosses of running season events, the Hunting House), so the tooltip also shows the extra effect only while its enemy is around, as 3.3 did |

Old event screens that are not on our calendar (Easter 2013–2020, Valentine 2013/2016, Sakura
2016/2017/2020, Christmas 2013/2015, Halloween 2012/2013, anniversaries 2–5, Soccer Fever 2014,
Zodiac 2014...) are only reachable when such an event runs; they are ported with their event.

## Next

Rows 1 to 15 of "Missing systems" above are done (row 15: 2026-11-11): the game is complete as
far as our sources go. Next is the release work, in this order: release protection (protected
SWFs, sources stay local), the app shells (Windows launcher, Android APK, iOS PWA entry), the
final verification with the Source and Compiled folders, then the community setup guide.

The older plan that stood here (2026-10-19: effects of the waiting gear, the item kinds, the Ninja
Sage panels to port) is done as the Status table and rows 1 to 13 show; what was left of it was
row 14 (done). Keep in mind for new battle effects: 3.3 reads equipment effects
per kind (e.g. `Formula.as` max HP: back items take `effect_max_hp_fix_num`, accessories only
`effect_max_hp_present`), so a new effect needs the kind's branch in the client and the engine.

## Battle effect work log

- 2026-10-18: `patches/code_library/ninjasaga/data/Formula.as` — accessories read fixed max HP
  (`effect_max_hp_fix_num`) and fixed max CP (`effect_max_cp`, a 3.3 bug: its own accessories
  carried it but it was never read). `tools/battle-port/transpile.mjs` overlays ENGINE_PATCHES
  so pvp-server runs the same code (run with `--src <decompiled code_library scripts>`; FFDec's
  own export exits with an error). `effects.py` CODE_VERIFIED lists types checked in code.
  Checked: Broken Compass +250 HP / +250 CP in game; pvp tests pass.
- 2026-10-18: `patches/code_library/ninjasaga/battle/BattleProcessor.as` (FFDec rebuild works in
  Ruffle: battles verified) — accessories block (`backitem_guard`), weapons give CP every turn
  (`add_cp_amount`), back items inflict bleeding / blind / chaos on the attacker (`attacker_stun`
  was already in 3.3's code). `Formula.as`: weapons with max HP / CP %. Checked in game: CP
  restore per turn +75 with Kupat Bundle.
- CP cost (`reduce_cp_require`) differs per kind: weapons store the share still paid (95 = 5% off;
  0 + chance = "x% chance to use a jutsu without CP"), back items the percent taken off with a
  chance. `effects.py` converts accordingly.
- 2026-10-18 (later): weaken → `pet_weaken` / `pet_weaken_fix_num`; darkness → `dodge_reduction` +
  `blind`; reduceCP (value in `amount_cp`) → `reduce_target_cp`; crit concentration →
  `critical_success_to_add_chance`; accessories "ignore block" (attacker side, skips every guard);
  back items weaken / slow / numb the attacker and guard below x% HP. Ninja Sage data slips are
  normalised (passive self buffs filed as "enemy", `nunber`, missing target).
- Server: equipping checks level and Ninja Emblem too (`GearService::owned`, test-economy).
- More direct equivalents (same numbers in both games where both have the item idea): stun →
  `defender_stun`, rebound all → `rebound_dmg_percent` 100, heal on crit → `critical_add_hp_percent`,
  heal when hit → `defender_restore_hp_present`, % damage to HP → `received_dmg_restore_hp`, burn the
  attacker → `received_damage_burn_target`, transform, accuracy below HP → `add_dodge_reduction_below_hp`,
  recover below CP (`active_when` → `chance`). New code: weapons `power_up_by_hp` (x% of max HP as
  extra damage), accessories bleed the attacker.
- Still waiting (48): Ninja Sage-only statuses (frostbite, blaze, demonic / dark curse, infection,
  hemorrhage, sleep, distract, plague), HP-threshold buffs on back items, attribute change,
  accessory CP cost (needs `Character.as` too), back `power_up_by_hp` (`CharacterBattle`).
