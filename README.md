# ForeverTweaks

Personal tweaks addon for **World of Warcraft: Forever** (Interface 16001). It started as **QuestFilter**, a vanilla-quest auto-accepter. One-time setups are removed once they have run; only features that act every session stay.

Main character: Ruzangrad (Human Retribution Paladin). Alt: Bankstander.

## Install

The live addon folder is a junction to this repository, so edits here are what the game loads:

```powershell
New-Item -ItemType Junction -Path "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\ForeverTweaks" -Target "C:\Users\m_ren\repos\ForeverTweaks"
```

Then enable **ForeverTweaks** in the AddOns list at character select. A new addon folder needs a full game restart; code changes only need `/reload`.

## Commands

| Command | Old alias | What it does |
|---|---|---|
| `/ft` | | Lists the commands |
| `/ftquests` | | Turns vanilla quest automation on or off |
| `/ftlayout` | `/qflayout` | Re-applies the HUD layout (Edit Mode plus the swing timer position), then `/reload` |
| `/ftparty` | `/qfparty` | Re-applies the party frame layout |
| `/ftperf` | | Lists the 8 loaded addons with the most frames over 10 ms this session (game's addon profiler), then the 8 using the most memory |

Layout commands refuse to run in combat. ForeverThreat's `/ft` alias is moved to `/fthreat`.

## Features

### Vanilla quest automation

- Quests whose ID is in `ForeverTweaksVanilla` (`VanillaIDs.lua`) are accepted and turned in automatically, from gossip, quest-greeting and quest dialogs.
- New Forever quests are left alone so they can be read.
- Rewards are only taken automatically when there is at most one choice.
- Hold **Shift** at the NPC to handle a quest by hand. `/ftquests` toggles it.

### Judge Cycle macro

- Account macro with the Judgement icon: `/castsequence reset=target Seal of the Crusader, Judgement, Seal of Righteousness, Judgement`.
- Created at login if missing.
- Placed once per Paladin (`ForeverTweaksDB.judgeCycleG`) on the main-bar button bound to G, if that button is empty.

### Minimap icons

Leatrix Plus hides LibDBIcon minimap buttons until you hover over the minimap. Follow The Arrow, Weather Forecast, Happy Camper, PlateSCT, Widsith, One Key Fishing, Mailworthy and MekkaBoy use custom buttons it cannot hide. ForeverTweaks hides each original and registers a LibDBIcon launcher in its place (prefix `QF_`, the original's icon). Positions are saved in `ForeverTweaksDB.icons`.

Bejeweled and Bejewelcraft get no button at all (their own settings switched off and the buttons hidden); open them with `/bej` and `/bjc`.

### GearedForever on demand

GearedForever is LoadOnDemand (`Update-ForeverAddons.ps1` re-adds `## LoadOnDemand: 1` to its .toc). `/geared` or `/gf` loads it, replays the login setup it missed (class, item tooltips, minimap button) and runs the command; it stays loaded until the next `/reload`.

### Instance-only addons

AbilityTimeline is LoadOnDemand (`Update-ForeverAddons.ps1` re-adds `## LoadOnDemand: 1` to its .toc after each update). ForeverTweaks loads it when you enter a dungeon or raid (`INSTANCE_ADDONS`); it stays loaded until the next `/reload`.

### HUD layout (`/ftlayout`)

The layout is set through the Edit Mode API. The screen is about 2133 x 1200 UI units.

- From the bottom center up: the XP bar at y 0, the main action bar at y 19, bar 2 at 66 and bar 3 at 113.
- All three bars are one row of 12 icons. The main bar's art and scrolling are hidden.
- The stance bar sits left of bar 3, at x -301. BetterSwingTimer is at CENTER 0, -425.

### Party frames (`/ftparty`)

- Raid-style party frames, 72 x 72, class colors, no background, stacked left of the player portrait, Blizzard's **Sort by Role**.
- Written into the saved Edit Mode layout (`C_EditMode.SaveLayouts`), applied on `/reload`.

**Taint warning.** Opening or closing Edit Mode from addon code, or giving the party frames a custom sort, taints the secure party frames on Forever ("secret number value ... tainted by ForeverTweaks"). `/ftlayout` opens Edit Mode from code, so it can raise that error; a `/reload` clears it.

### Witchcraft auto-connect

Does nothing while the Witchcraft addon isn't loaded (it is disabled on Ruzangrad).

- **First login:** shows the calibration strip for 40 s, then a popup with a Reload button (`ForeverTweaksDB.witchCalibrated`).
- **Every login:** `/witch bindprobe` once out of combat.
- **Recalibrating:** with the game closed, delete `region` from `tools\witchcraft-daemon\.local\config.json`, then in game `/run ForeverTweaksDB.witchCalibrated=nil` and `/reload`.

### Follow The Arrow arrow

A flat, smaller guide arrow (`Media\ArrowClean.tga`) in place of FTA's 3D sprite. FTA still picks the heading and color; its arrival arrow is left alone.

## Saved variables

`ForeverTweaksDB` (account-wide): `enabled` (quest automation), `icons` (minimap icon positions), `witchCalibrated`, `judgeCycleG` (per character).

## Maintenance

- **Vanilla quest list:** run `python -I update_ids.py` after Forever Quest Tint updates, with the game closed. It reads Quest Tint's `VanillaQuests.lua`, or falls back to wago.tools.
- **Syntax check before `/reload`:** `luajit -bl ForeverTweaks.lua`.
- **Saved variables:** edit only while the game is closed.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
