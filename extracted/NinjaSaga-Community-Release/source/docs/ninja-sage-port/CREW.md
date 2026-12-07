# Crew (checklist row 9)

3.3 has the Crew building but none of its 2015 screens. Ninja Sage has the whole system as five
screens plus a shop. We port Ninja Sage's screens onto the 3.3 building, with our own server rules
(Ninja Sage's server code for crews was never in our sources: only stubs).

## Entry points in 3.3

| Where | What 3.3 does | Port |
|---|---|---|
| Map `btnCrew` (shown above Lv 20; season number "07") | Lv < 40: "You have to be Lv40 or above"; else `CrewService.getCrewOpen` → `Popup_Crew_2015_Tutorial` | patch `MapBase.as` (`if(false)` today): show it again; after `getCrewOpen` open `Panel.gjCrew()` |
| `CrewService.getCrewOpen` | `{crew_open, account_locked}`; closed = "results are being calculated" | server: open except on the results day; banned = locked |
| Shop menu `crewShopBtn` → `Panel.show("crew_shop")` | missing panel | NS `Panels.CrewShop` (core panel from NinjaSage.swf, `core_panels.py CrewShop`), currency Merit |

## Ninja Sage screens (art: `tools/client-build/ns-panels.mjs` SCREENS → `client/gj/ns/*.swf`)

| Screen | NS code (`sources/decompiled/nsclient/scripts/id/ninjasage/features`) | Shows |
|---|---|---|
| CrewCreate | CrewCreate.as (505 lines) | no crew yet: create (1000 tokens), list/search crews, send a join request, token pool table |
| CrewVillage | CrewVillage.as (771) | hub: status (stamina, merit, rolls, crew gold/tokens, members, phase, season time left), 4 buildings (upgrade by master/elder), stamina popup, mini game popup, reward pages, buttons to Hall, Battle, Shop |
| CrewHall | CrewHall.as (1207) | members (role, stamina, damage, boss kills, donations), requests (accept/reject/reject all), invite by id, kick, promote elder, switch master, quit, rename (3000), announcement, donate gold/tokens, max members (+10, up to 40, cost new max × 10 crew tokens), history |
| CrewBattle | CrewBattle.as (1595) | 7 castles; phase 1: boss battles with recruited crew members; phase 2: attack castles (auto battle, 10 stamina), defend (defender list, wall recovery, switch role), ranks per castle, rewards, last season rewards |
| CrewMiniGame | CrewMiniGame.as (578) | mini game; energy per day (+Tea House), buy time/heart with tokens; rewards Vitality Gourd / Golden Stamina Roll |
| CrewShop | Panels/CrewShop.as + BaseShop "crew" | merit shop (GameData shop.crew) |

NS data (`sources/ninja-sage/game_data/56/gamedata.json` id "crew"): buildings (price, amount),
7 castle names, 5 bosses (ene_471 Wyvern, ene_2075 Manticore, ene_2076 Basilisk, ene_2087 Minotaur,
ene_2091 Pangolin; background mission_1037), rewards phase_1 [back_8001] / phase_2 [back_8002,
wpn_8001, skill_8001, wpn_8002, accessory_8001, back_8003, wpn_8003], minigame_rewards
[material_939 Vitality Gourd, material_941 Golden Stamina Roll], token_pool (base 60000; rank 1 45%,
2 20%, 3 13%, 4 8%, 5 4%, 6 to 10 2% each; merit per rank 100000, 75000, 50000, 25000, 10000, 5000).
Shop "crew": wpn_4037..4039, hair_8001..8004, set_8001..8004, back_4001, materials 939, 941,
819..823, 773 (NS `price_merit`).

Our ids: NS items are ported at 20000 + NS number (`tools/ninjasage/port_items.py`): wpn24037,
back28001, acsy28001, skill28001, set/hair 36002..36009 (crew clothing). Enemies:
`tools/ninjasage/enemy_ids.json` (ene_2075 → 20075, ene_2076 → 20076, ene_2087 → 20086,
ene_2091 → 20090; ene_471 = 3.3's own enemy471). Materials 939 (Vitality Gourd), 941 (Golden
Stamina Roll), 819..823 (Dragon Balls Packages) and 773 (Dragon Coins) are 3.3's own items (item939...,
category "currency"; 3.3's "Item Maximum": 50 gourds, 30 rolls). 3.3's own 2015 crew shop items:
wpn1173, back532, back533 (merit prices in 3.3's data). Data file: `tools/ninjasage/port_crew.py` →
gamedata `ns/crew.json`.

## Server: GjUi "crew" (one panel, actions = Ninja Sage's endpoints)

`App\Game\Ui\Panels\Crew` (+ `App\Game\Crew\*` for rules), views by tab, actions:

| NS call (`id/ninjasage/Crew.as`) | Our action | Answer fields the NS screen reads |
|---|---|---|
| season, season/pool, season/previous | view `season`, `pool`, `previous` | `season {phase, timestamp}`, `t` (pool), last season rewards |
| player/crew | view `crew` | `crew {id, name, master_id, elder_id, members, max_members, golds, tokens, kushi_dango, tea_house, bath_house, training_centre, announcement}`, `char {stamina, max_stamina, merit, role, role_limit_at}` |
| player/stamina, stamina/refill, stamina/upgrade-max | `stamina`, `refill`, `maxstamina` | `char`; refill `data {currency_type 1 token / 2 roll, currency_used, currency_remaining, restored_stamina}` |
| create, rename | `create`, `rename` | status ok |
| request/available(+search), player/request/{id} | view `crews`, `request` | `crews [{id, name, members, max_members, ranking}]` |
| request/all, request/{id}/accept\|reject, request/all/reject, request/{char}/invite | view `requests`, `accept`, `reject`, `rejectall`, `invite` | `requests [{char_id, name, level}]` |
| player/crew/members, player/kick, player/promote-elder, player/switch-master, player/quit | view `members`, `kick`, `elder`, `master`, `quit` | `members [{char_id, name, role, stamina, damage, boss_kill, gold_donated, token_donated}]` |
| player/donate/{n}/golds\|tokens | `donategold`, `donatetoken` | `g`, `t` (player's left) |
| upgrade/building/{id}, upgrade/max-members | `upgrade`, `maxmembers` | `max_members` |
| announcements, history | `announce`, view `history` | `histories` ("<br />" lines) |
| battle/castles(/id), castles/{id}/ranks, defenders, attackers, role/switch, castles/{id}/recovery, recover | views `castles`, `ranks`, `defenders`, `attackers`; `role`, `recovery`, `recover` | `castles [{id, name, owner_id, owner_name, wall_hp %, defender_hp %}]`, `a` (notice), `defenders [{id, name, level, hp}]`, recovery `{n, a, f, g, t}` |
| battle/phase1/start → battle, finish via the 3.3 boss battle | `fight` (phase 1) | GjUi `battle` (boss + up to 2 recruited members), damage battle (`gj_damage`) |
| battle/phase2/start | `attack` (phase 2, server-resolved) | `{b, w, l, d, m, s}` |
| player/minigame, start, finish, buy/{1\|2} | view `minigame`, `mgstart`, `mgfinish`, `mgbuy` | `energy`, `c`, `t`, `r` |

## Rules (Genjutsu)

Settings in `config game.crew` (Site Settings, Game: Crew for the money ones).

- **Season**: `game.seasons.crew_days` (28) from `Seasons` (number shown on the building). Days 1 to 11
  preparation (phase 0: crews form, upgrade, mini game, shop; no battles), days 12 to 15 **Phase 1**,
  days 16 to 27 **Phase 2**, day 28 results (`crew_open` false). Ninja Sage's Season 18: start the
  1st, Phase 1 the 12th, Phase 2 the 16th.
- **Crew**: create 1000 tokens (Lv 40+, not in a crew), name 3 to 16 letters/digits/spaces, unique;
  max members 20 (NS starts low and grows by 10 up to 40; cost new max × 10 crew tokens); master,
  one elder, members; rename 3000 crew tokens, 30-day cooldown, closed the last 7 days; quit/kick:
  rejoining another crew waits 24 h; the master cannot quit while others remain (switch master first).
- **Donations**: gold and tokens into the crew funds (crew gold, crew tokens); buildings level 1 and 2
  cost 1,000,000 crew gold, level 3 4000 crew tokens (NS data): Kushi Dango +30/40/50 wall life per
  30 min (free recovery), Tea House +2/3/5 mini games a day, Bath House +3000/6000/9000 wall life max,
  Training Centre +10/20/30 stamina per 30 min.
- **Stamina**: max 100, regen 30 (+Training Centre) every 30 min; refill +50 for 1 Golden Stamina
  Roll or 10 tokens; max +50 for 500 tokens up to 200. A battle costs 10.
- **Phase 1**: each castle is attacked by a random boss (level = ninja level to +5); a battle takes up
  to 2 recruited crew members and lasts 10 turns (phase1_turns); the damage done counts for the crew
  on that castle (ranks per castle), merit = damage x merit_per_damage (0.2), boss kill = the boss's
  whole HP dealt. A ninja who falls keeps the damage done before (3.3 signs a lost battle's result
  with "|1|", EventBattles::reportedDamage reads both). The counter adds up the damage dealt like
  Ninja Sage (Battle.addToTotalDamageDoneToEnemies): a boss that heals does not take it back. At the
  end of Phase 1 every castle goes to the crew with the most damage on it (one castle per crew).
- **Phase 2** (Ninja Sage's "life bar" units: its Bath House adds 3000 to 9000, a gourd mends 50, 50
  tokens mend 100): owners defend, the rest attack. An attack (10 stamina) is resolved on the server:
  power = level x 2 + 20 (+-20%, ~180 at Lv 80; config game.crew.attack); it hits the wall first
  (10000 + Bath House), then a random defender (life = level x 10): the stronger power wins, a lost
  hit does half. Merit = damage x 2. Wall and defenders at 0: the castle goes to the attacking crew
  with the most damage on it this round; bars refill. Role switch (attacker ↔ defender) every 6 h.
  Wall recovery: free every 30 min (20 + Kushi Dango 30/40/50), 1 Vitality Gourd = 50, 50 tokens = 100.
- **Bosses' AI** (all Ninja Sage enemies, code_library Enemy.gjNsAction, data gj_ai): Ninja Sage's
  own rule, a random ready attack each turn or its priority sets, one cooldown per attack. The 3.3
  AI of the ported class shared one cooldown between all attacks and opened with the longest one
  (the Minotaur shielded itself for 50 turns on turn 1, so Phase 1 against it did 0 damage).
- **Merit**: personal currency (Crew Shop) from battles; season-end merit by crew rank (NS table).
- **Token pool**: base + a share of the tokens players spend on crew war (refills, max stamina,
  recoveries, mini game buys), capped; split by crew rank (NS shares), each crew's part shared by its
  members, sent by in-game mail. Crew rank = castles held at the end, then season merit.
- **Castle rewards** (NS: CrewBattle's castle reward box shows `castles[i].reward`): castle slot i
  gives `rewards.phase_2[i]` to every member of the crew holding it at the season's end (one item
  per castle held); Phase 1 fighters get `rewards.phase_1`. "Last Season Reward" lists each castle's
  final owner and item (SeasonEnd summary `castles`).
- **Abuse limits**: everything server side (one transaction, row locks, strict numbers, like the
  Market); battle results only through BattleGuard; same-device accounts cannot be in one crew's
  recruit list for rewards.

## Order of work

1. DONE: data `ns/crew.json` (buildings, castles, bosses, rewards, token pool, shop with merit prices).
2. DONE (server, tests/Feature/CrewTest.php): tables (migration 2026_11_08_000100), `App\Game\Crew`
   (CrewSeason, Crews, Castles, Pool, Ranking, SeasonEnd, MiniGame), GjUi panel `Panels\Crew`
   (+ `GjUi.say` for free text), `CrewService.getCrewOpen`, Phase 1 battle finish in
   `HuntingService::getBossReward`, automation "crew" (`crew:tick`).
3. Client: ns-panels SCREENS + CrewShop core panel; `Panel.gjCrew*` (Create, Village, Hall, Shop);
   MapBase button.
4. Battles: castles, phase 1 fights (damage battle + recruits), phase 2 attacks, defenders, recovery,
   roles; season end job (castles, pool, rewards by mail); CrewBattle screen.
5. Mini game screen; admin pages (crews, seasons); tests; in-game test; checklist row 9 done.

## Status (2026-11-08)

- Steps 1 and 2 DONE (server, tests/Feature/CrewTest.php).
- Art DONE: client/gj/ns/CrewCreate/CrewVillage/CrewHall/CrewBattle/CrewMiniGame.swf, CrewShop.swf,
  ItemBuyConfirmation.swf (`core_panels.py --class Popups.ItemBuyConfirmation ItemBuyConfirmation`),
  gj/ns/bg/mission_1037.swf. CrewBattle's ranking header says "Damage" (ns-panels.mjs TEXTS; ns-texts.py
  now also changes text fields).
- Client IN Panel.as (`Panel.gjCw*`; the earlier part A / part B drafts were removed):
  CrewCreate, CrewVillage, CrewHall, CrewBattle (Phase 1 foe battles with up to 2 recruited crew members,
  gjCwFight / gjCwAfterBattle from gjSideButtons; Phase 2 attacks with NS's animation, defence, recovery,
  role), Crew Shop (NS BaseShop tabs, char_mc preview, ItemBuyConfirmation quantity), CrewMiniGame.
  Panel.show("crew_shop") -> gjCwShopOpen; MapBase btnCrew shown above Lv20, opens Panel.gjCrew.
- Server additions: views `last` (the Phase 1 battle just fought), castles' `reward`, ranks with members,
  shop items with name / level, state `data.boss_levels`.
- Admin: Classic server > Crews (members, history, rename, close by super-admins) and Crew seasons
  (castle results); Site Settings > Crew war (on/off, level, token prices, pool). Tested by CrewTest.
- Tested in game (2026-11-08): building and season label, Create (rewards pages, list, create), Village
  (status, buildings, upgrade refusal, stamina box), Hall (profile, member list, history, announcement,
  gold donation), Crew Shop (tabs, try-on, quantity box, not-enough-merit, a purchase), mini game
  (tutorial, stage 1, losing), Battle in every phase: preparation notice, rewards and last season,
  Phase 1 (foe detail, recruit list, 10-turn battle, damage counted on a loss, ranking), Phase 2 (own
  castle: defenders, free and token recovery, role both ways; attacks with NS's animation and with
  Skip Animation on a rival's wall and defender, the castle taken, an ownerless castle).
- Fixed while testing: the ported enemies' AI (see Rules), a lost battle's damage, the Phase 2 scale,
  "special" enemy actions threw in Battle.attackHit_CB, the Hall's member list popups, the shop model's
  own hair ("hair_01_0"), long names cut off in one-line boxes (gjCwT shrinks them).
- To test locally: phases move with config game.crew.phases (days); clean the season's castles, damage
  and battle rows afterwards.
