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
| `/ftlayout` | `/qflayout` | Re-applies the HUD layout (Edit Mode) |
| `/ftui` | | Shows the UI mode; `/ftui standard`, `/ftui immersive` or `/ftui competitive` switches it and reloads |
| `/ftperf` | | Lists the 8 loaded addons with the most frames over 10 ms this session (game's addon profiler), then the 8 using the most memory |

Layout and UI commands refuse to run in combat. ForeverThreat's `/ft` alias is moved to `/fthreat`.

## Features

### UI modes (`/ftui`)

Per character (`ForeverTweaksDB.ui`), Standard by default.

| Mode | What it is |
|---|---|
| `standard` | The usual HUD. GW2 UI is switched off for the character. |
| `immersive` | GW2 UI with Darens' "GW2 immersive" profile: GW2 action bars (bottom-right on mouse over, bottom-left in combat), HUD background art, health globe at the bottom. |
| `competitive` | GW2 UI with Darens' "GW2 Competive" profile: no HUD background, the game's own action bars, health globe in the player frame's spot (BOTTOM -340, 335). |

- The two profiles are in `GW2Profiles.lua` and go into GW2 UI as "FT GW2 Immersive" and "FT GW2 Competitive" the first time a GW2 mode loads (`ForeverTweaksDB.gw2Import`; raise `GW2_IMPORT` in the code to import them again, which drops moves made in GW2 UI since).
- Changed from the video so this setup's addons keep their jobs in every mode: GW2 UI's party and raid frames (Danders), bags (Bagnon), minimap (Leatrix Plus), quest tracker (Questie, Polestar) and XP bar (SmoothExperienceBar) are off, and PlateSCT counts as a combat text addon so GW2 UI leaves the game's combat text settings alone.
- The target frame sits where Standard has it (BOTTOM +340, 335) in all three; the Arc Auras stack and the CDTL3 lane don't move. The Edit Mode layout is the same in every mode. The video's Edit Mode and Cooldown Manager strings aren't used.
- The profile is made active at login, before GW2 UI builds its frames, so a switch takes one reload. GW2 UI's setup guide is skipped.
- A character not in a GW2 mode that loads GW2 UI gets it switched off, with a Reload popup.

### No games on flights

Every login, every character: Bejeweled doesn't open or start a game on a flight, JewelDoku's flight open mode is off, MekkaBoy doesn't open on flights, and Polestar's "Play a game?" card is off (`arcade.game` "none"). Bejeweled's saved game is cleared, because a continued game comes back with an empty board on Forever (new games are fine).

### Vanilla quest automation

- Quests whose ID is in `ForeverTweaksVanilla` (`VanillaIDs.lua`) are accepted and turned in automatically, from gossip, quest-greeting and quest dialogs.
- New Forever quests are left alone so they can be read.
- Rewards are only taken automatically when there is at most one choice.
- Hold **Shift** at the NPC to handle a quest by hand. `/ftquests` toggles it.

### Macros

Account macros, created at login when missing:

- **Judge Cycle** (Judgement icon): `/castsequence reset=target Seal of the Crusader, Judgement, Seal of Righteousness, Judgement`.
- **Weightstone**: uses the worst weightstone in the bags first (Rough, Coarse, Heavy, Solid, Dense) on the main hand and accepts the replace-enchant popup; rewritten out of combat when the bags change.
- **CraftBuddy** (Blacksmithing icon): `/craftbuddy`, when CraftBuddy is loaded.

### Minimap icons

Leatrix Plus hides LibDBIcon minimap buttons until you hover over the minimap. PlateSCT, Widsith, One Key Fishing, Mailworthy, MekkaBoy, CDTL3, Windup, PassLoot Forever and Forever Smart Graphics use custom buttons it cannot hide. ForeverTweaks hides each original and registers a LibDBIcon launcher in its place (prefix `QF_`, the original's icon). Positions are saved in `ForeverTweaksDB.icons`.

Bejeweled and Bejewelcraft get no button at all (their own settings switched off and the buttons hidden); open them with `/bej` and `/bjc`.

### Minimap coordinates and FPS

At login the game's own player coordinates are turned on under the minimap (`minimapShowPlayerCoords`; Leatrix Plus positions them), with an FPS line under them that updates once a second. Skipped while EllesmereUI's Minimap is loaded.

### Instance-only addons

AbilityTimeline is LoadOnDemand (`Update-ForeverAddons.ps1` re-adds `## LoadOnDemand: 1` to its .toc after each update). ForeverTweaks loads it when you enter a dungeon or raid (`INSTANCE_ADDONS`); it stays loaded until the next `/reload`.

### HUD layout (`/ftlayout`)

The layout is set through the Edit Mode API. The screen is about 2133 x 1200 UI units.

- From the bottom center up: the XP bar at y 0, the main action bar at y 19, bar 2 at 66 and bar 3 at 113.
- All three bars are one row of 12 icons. The main bar's art and scrolling are hidden.
- The stance (aura) bar is a vertical column left of bars 2 and 3, at BOTTOM -287, y 66.
- The player and target frames sit level with the middle of the Arc Auras stack, at BOTTOM -340 and +340, y 335.

**Taint warning.** `/ftlayout` opens Edit Mode from code, which can taint the secure party frames on Forever ("secret number value ... tainted by ForeverTweaks"); a `/reload` clears it.

### Every login

- The game's Cooldown Manager and swing timer stay off (Arc Auras shows both). The Cooldown Manager is left alone while EllesmereUI's Cooldown Manager is loaded.
- CDTL3: Ruzangrad is switched back to its "Ruzangrad - Paladin" profile (Forever's character key changes between sessions).
- ForeverRecipes: the "DE value" and "Disenchant possibilities" tooltip lines are off on Ruzangrad and back on for other characters (`ForeverTweaksDB.frDEOff`).
- PassLoot Forever: Ruzangrad's stat score uses the Retribution weights (`PassLootForeverDB.statPreset`, keyed by character GUID, which can change between sessions).
- WaypointUI: a map waypoint is super-tracked again when nothing is, so its marker draws.
- Perf log: every loaded addon's profiler numbers are saved at logout (`ForeverTweaksDB.perfLog`, last 5 sessions).

### EllesmereUI Cooldown Manager (Ruzangrad)

While EllesmereUI's Cooldown Manager is loaded, Ruzangrad's bars follow the Arc Auras paladin layout:

- **Cooldowns bar:** Rotation (Holy Strike, Judgement, Consecration, Seal of Righteousness, Hammer of Wrath, Holy Shield, Holy Shock, Light's Vigil).
- **Utility bar:** Utility and Defences spells, then both trinkets, then the first healing and mana potion found in the bags.

Arc Auras matches spells by name, so the IDs are looked up at login (the rank you know). Each spell is added once, the first login it is known, so spells learned later join the bar; one removed in EllesmereUI stays removed. The first run replaces EllesmereUI's default picks and shows a Reload popup (`ForeverTweaksDB.euiCdm`; set it to nil to lay the bars out again).

### Dispel icon

A 64 px icon for a debuff on you that you can dispel (the game's `HARMFUL|RAID` filter), at BOTTOM +230, +720 (`DISPEL_X`, `DISPEL_Y`, `DISPEL_SIZE` in the code). It is the game's own aura container (`CustomAuraContainerTemplate`), since addons may not read your auras in combat: the game fills the icon, swipe and stack count.

### Dungeon complete fanfare

When a dungeon's final boss dies, DBM's victory fanfare plays (`DBM-CoresoundsVictorySmoothMcGroove_Fanfare.ogg`, DBM's default boss-kill sound on Retail; needs DBM-Core). The final boss comes from Forever Dungeon Journal for the dungeon you are in; its run log finishing a run (every boss down) also plays it. Once a minute at most. `/ftfanfare` plays it to test.

### Witchcraft auto-connect

Does nothing while the Witchcraft addon isn't loaded.

- **First login:** shows the calibration strip for 40 s, then a popup with a Reload button (`ForeverTweaksDB.witchCalibrated`).
- **Every login:** `/witch bindprobe` once out of combat.
- **Recalibrating:** with the game closed, delete `region` from `tools\witchcraft-daemon\.local\config.json`, then in game `/run ForeverTweaksDB.witchCalibrated=nil` and `/reload`.

## Saved variables

`ForeverTweaksDB` (account-wide): `enabled` (quest automation), `icons` (minimap icon positions), `ui` (UI mode per character), `gw2Import` (GW2 UI profiles imported), `euiCdm` (EllesmereUI Cooldown Manager spells added), `frDEOff`, `witchCalibrated`, `perfLog`. Flags of one-time setups that were removed (`arcTweak*`, `df*`, `mf*`, `pp*`, `cdtl3*`, `craftBuddy`, `sctBalanced`, `polestarPin`, `judgeCycleG`, `weightstoneBar`, `arcPaladin`, `fsgSetup`) are no longer read.

## Maintenance

- **Vanilla quest list:** run `python -I update_ids.py` after Forever Quest Tint updates, with the game closed. It reads Quest Tint's `VanillaQuests.lua`, or falls back to wago.tools.
- **Syntax check before `/reload`:** `luajit -bl ForeverTweaks.lua`.
- **Saved variables:** edit only while the game is closed.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
