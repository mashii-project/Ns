# Known issues

These are player reports collected near the end of the project. **None of them was fixed and none was
reproduced during the preparation of this release.** Player names and accounts were removed. Server logs
of the live server are not part of the package and were not linked to these reports.

Status values: **Reported** (a player said so), **Verified** (reproduced by the team), **Not reproduced**,
**Needs further investigation**, **Insufficient information**.

"Possible area" lines point to code that a developer would look at first. They are starting points, not
diagnoses.

A general hint: the 3.3 client turns **every** server error reply into a "lost connection" screen. Several
disconnect reports below may be a server-side `GameError` that the client cannot display.

| # | Issue | Status |
|---|---|---|
| 1 | Winter Gacha weapon causes connection error when equipped | Reported · Needs further investigation |
| 2 | Daily Task reward screen displays incorrectly | Reported · Insufficient information |
| 3 | Christmas Gacha prize list is not clickable | Reported · Needs further investigation |
| 4 | Eudemon Garden enemy order | Reported · Needs further investigation |
| 5 | Clan: 2,000,000 reputation for a jutsu | Reported · Needs further investigation (may be by design) |
| 6 | Duplicate gacha hair style | Reported · Needs further investigation (may be by design) |
| 7 | Colour choice / one point deducted | Reported · Insufficient information |
| 8 | Item description/effect not shown for items in the lowest rows | Reported · Needs further investigation |
| 9 | Locked Eudemon monster can be attacked, then disconnect | Reported · Needs further investigation |

---

## 1. Winter Gacha weapon — connection error on equip
- **Current behaviour (reported):** equipping a weapon won from the Winter Gacha event shows the
  connection error.
- **Expected:** the weapon is equipped like any other.
- **Steps (from the report):** win a weapon in the Winter Gacha → open gear → equip it.
- **Workaround:** none known; reloading the game returns to the previous gear.
- **Possible area:** the item's data in `server/storage/app/gamedata` (ported Ninja Sage weapons use
  id + 20000), the equip call in `GearService`, and `GameData::block()` (staff-only/blocked items throw an
  error, which the client shows as a disconnect). Which weapon was reported is not known.

## 2. Daily Task reward screen
- **Current behaviour (reported):** the screen for claiming daily task rewards is displayed wrongly.
- **Expected:** the normal reward window.
- **Steps / screenshot:** not available.
- **Workaround:** none known.
- **Possible area:** `DailyTaskService`, the client's daily task panel; Ruffle rendering differences
  (WebGL/canvas lack `BitmapData.draw` and some filters).

## 3. Christmas Gacha — prize list not clickable
- **Current behaviour (reported):** the prize list cannot be opened, so players cannot see the rewards.
- **Expected:** clicking shows the list of possible prizes.
- **Workaround:** none known; the prizes are defined in `config/gjui.php` (`gacha_christmas`).
- **Possible area:** the Christmas Gacha is the `DailyGacha` panel with a seasonal configuration
  (`config/gjui.php`); the prize-list button of the Ninja Sage screen may not be wired for this variant.

## 4. Eudemon Garden enemy order
- **Current order (reported):** SS, SS, A, A, B, B, C, C, C, C.
- **Order the player expected:** C, C, B, B, A, A, S, S, SS, SS.
- **Notes:** on the server the rooms are listed from 1-star to 5-star (`config/game.php` →
  `eudemon.rooms`); the order shown in the client panel may come from the client. Whether the report is
  about display order or difficulty labels was not clarified.
- **Workaround:** none needed for play.

## 5. Clan reputation needed for a jutsu
- **Report:** getting a jutsu from the clan requires 2,000,000 reputation.
- **Not confirmed** whether this is a bug or the intended cost. No 2,000,000-reputation jutsu price was
  found by a quick search; 2,000,000 appears as a clan building gold cost (`app/Game/Support/Clans.php`).
  `CLAN_SEASON_RESET_REPUTATION=true` resets reputation each clan season, which may make high costs
  unreachable.

## 6. Duplicate hair style from a gacha
- **Report:** a gacha can give a hair style the player already owns; the duplicate does not stack and
  cannot be sold.
- **Not confirmed** whether this is intended. The Style Shop refuses buying an owned hair style
  (`StyleService`), but gacha rewards go through a different path.
- **Workaround:** none.

## 7. Colour choice — point deducted
- **Report:** a colour should be blue, and clicking it removes one point. The player sent a video
  (`4.mp4`).
- **The video was not available** when this document was written; the screen and the exact steps are
  unknown.

## 8. Item description/effect not visible for bottom-row items
- **Report:** for items in the lowest rows of the inventory (e.g. back items, weapons), the description
  and effect tooltip are not shown.
- **Expected:** the tooltip appears for every slot.
- **Possible area:** tooltip placement near the bottom edge of the stage (client patch
  `tools/client-build/patches/ninja_saga/ninjasaga/data/TooltipData.as`), the game window height
  (`stageHeight` 565 in the build).

## 9. Locked Eudemon monster — attack, then disconnect
- **Report:** a not-yet-unlocked Eudemon monster can be attacked, and the player is then disconnected.
- **Expected:** the locked monster cannot be selected, or a clear message is shown.
- **Possible area (not confirmed):** `EudemonService::startHunting()` refuses a boss above the player's
  level with a `GameError` ("Your level is too low for this boss."). The 3.3 client shows that reply as a
  lost connection. If so, the server is right to refuse and the client should not offer the button.

---

## Other known limitations
- **Performance:** Ruffle is slower than the Flash Player; players reported lag. Phones use the WebGL
  renderer; some devices fall back to other renderers.
- **Ruffle rendering:** missing `BitmapData.draw` and some filters on WebGL/canvas (text outlines can
  disappear).
- Some Eudemon battle logs arrive empty (1 round, no gear); rewards are not affected but the battle audit
  cannot check them.
- Logging into the same account twice drops the first session silently.
- No native PC or mobile client exists; the Windows/Android apps are website wrappers.
