# Changelog

## Unreleased

- Minimap: Follow The Arrow, Weather Forecast, Happy Camper and PlateSCT buttons join the Leatrix hover group; Bejeweled and Bejewelcraft buttons are hidden.

- GearedForever loads on demand: `/geared` or `/gf` loads it and replays its login setup.

- Trimmed to the features that act every session (774 to 357 lines). Removed one-time setups that have all run (Waypoint UI, Magic Eraser, Threat Plates, ItemRack, One Key Fishing keys, bar stacking, party role sort, player frame numbers, Talents Forever build) and code for parked addons (Queston Forever, Platynator, Pally Seal Cooldowns, Details!, TUI Compass, LootGoblin). Dropped `/ftdump` and the macro restore list (the macros exist). Saved variables cleaned to `enabled`, `icons` and `witchCalibrated`.

- New account macro Judge Cycle (Judgement icon): `/castsequence reset=target` Seal of the Crusader, Judgement, Seal of Righteousness, Judgement. Placed once per Paladin on the main-bar button bound to G when that button is empty.

- ForeverThreat's `/ft` alias becomes `/fthreat`, so `/ft` stays ForeverTweaks' help.

- Quest automation also works at quest-greeting NPCs (several quests, no gossip text), which only fire `QUEST_GREETING`; before, those were never picked up or turned in.

- AbilityTimeline loads only in dungeons and raids (`INSTANCE_ADDONS`); its .toc is LoadOnDemand.

- Queston Forever parked; Questie is the quest helper again. Removed the one-time step that turned off Questie's nameplate icons (`questiePlatesOff`). The Queston setups stay but do nothing while it isn't loaded.

- `/ftperf`: the addons with the most slow frames this session, from the game's addon profiler, and the addons using the most memory.

- Talents Forever: Ruzangrad's Ret build (popular #1 with Vindication, Precision at 41-48) is loaded into the planner at login whenever the stored code differs (`ForeverTweaksDB.tfBuild`).

- Nameplates showed three quest markers at once. Threat Plates' quest widget (`ForeverTweaksDB.tpQuestOff`) and Questie's nameplate icons (`ForeverTweaksDB.questiePlatesOff`) are turned off once; Queston Forever's mark stays.
- Queston Forever's plate mark is anchored to Threat Plates' health bar (when its side is "right"), so it sits right beside the bar instead of far off to the side.
- MekkaBoy's minimap button joins the Leatrix hover group.
- Queston Forever's minimap shows only turn-in pins; objective dots and available-quest marks hid gathering nodes (`ForeverTweaksDB.questonMinimap`).
- Magic Eraser: Auto-Vend and the login chat line turned off once (`ForeverTweaksDB.magicEraserSetup`); Leatrix Plus keeps selling grays.

## 1.1.0 - 2026-11-07

- Mailworthy's minimap button joins the Leatrix hover group.
- Threat Plates: nameplates 20% smaller and no cast-target name under the cast bar, applied once (`ForeverTweaksDB.tpSetup`).
- Queston Forever: selecting a quest no longer sets a waypoint or super-tracks it (`ForeverTweaksDB.questonSetup`), so Follow The Arrow's waypoint stays. Its minimap button joins the Leatrix hover group.
- Dropped the `/qf` alias for `/ftquests`; Queston Forever uses `/qf`.
- ItemRack Universal: cooldown numbers and set names in tooltips turned on once (`ForeverTweaksDB.itemRackSetup`).
- Platynator: NPC name text 25% smaller in every design, applied once (`ForeverTweaksDB.platyNameSmall`).

- Witchcraft auto-connect:
  - On the first login, the calibration strip is shown for 40 s, then a popup offers a reload (`ForeverTweaksDB.witchCalibrated`). Calling `ReloadUI()` from a timer is blocked ("Interface actions failed because of this AddOn").
  - On every login after that, `/witch bindprobe` runs once out of combat.
  - The daemon itself is started and stopped by Playnite with the game.

## 1.0.1 - 2026-11-07

- Fixed a Lua error, "secret number value ... tainted by ForeverTweaks", in the party frames:
  - `/ftparty` now writes the Edit Mode layout directly instead of opening and closing Edit Mode.
  - Dropped the custom "you last" sort. Blizzard's Sort by Role is used instead.
- Player frame health and mana are shown as numbers.

## 1.0.0 - 2026-11-07

- Renamed QuestFilter to **ForeverTweaks**:
  - The saved variables `QuestFilterDB` became `ForeverTweaksDB`, with all one-time flags carried over.
  - The vanilla quest table `QuestFilterVanilla` became `ForeverTweaksVanilla`.
- New commands: `/ft` (help), `/ftquests`, `/ftlayout`, `/ftparty` and `/ftdump`. The old `/qf*` commands still work.
- `update_ids.py` reads Forever Quest Tint from the real AddOns folder, because the addon folder is now a junction to this repository.

## History as QuestFilter

- 2026-11-07: Party frames are raid-style class-colored squares beside the portrait, sorted tank > healer > dps > you (`/qfparty`). LootGoblin's minimap button is moved into the hover icon group.
- 2026-11-06:
  - One-time setups: Waypoint UI navigator distance, the Platynator Jamestone import and the Details! Forever theme.
  - Removed the Tempo button and the Fish Button steps.
- 2026-11-05:
  - `/qflayout` and `/qfdump` for the HUD layout by code.
  - Action bar stacking.
  - One Key Fishing keys (K and Shift-K).
  - Minimap icon wrapping for Widsith, Pally Seal Cooldowns and One Key Fishing.
- 2026-11-04: Macro restore with icons (Attack uses Ashbringer, HS Downrank uses Crusader Strike).
- Earlier: vanilla quest auto accept and turn-in, with new Forever quests left alone; `update_ids.py`.
