# Changelog

## Unreleased

- Dispel icon: a 64 px icon for a debuff on you that you can dispel, at BOTTOM +230, +720, built on the game's aura container so it works in combat.
- Removed one-time setups that have run: Forever Smart Graphics setup (`fsgSetup`) and the DandersFrames dispel-only debuff and solo-mode settings (they stay saved in DandersFrames).

- Dungeon complete fanfare: DBM's victory fanfare (DBM-Core SmoothMcGroove_Fanfare.ogg, its default boss-kill sound) when a dungeon's final boss dies or Dungeon Journal's run log marks the run complete. `/ftfanfare` plays it.

- Character window: Talents Forever's side tab moves one place down so Gear Herald's tab (same spot) is not covered. The minimap FPS line shows again with Forever Smart Graphics loaded.

- Forever Smart Graphics: one-time setup (Smart mode, target 100, Fidelity, Smooth), its minimap button wrapped, our minimap FPS line skipped while it is loaded.

- Removed the GearedForever loader (`/geared`, `/gf`): GearedForever is parked, Gear Herald replaces it.

- PassLoot Forever: Retribution stat weights for Ruzangrad every login; its minimap button joins the wrapped buttons.

- Seal running out flash: added, then removed (the client hides auras from addon code in combat, so it could not work).

- EllesmereUI Cooldown Manager for Ruzangrad, from the Arc Auras paladin layout: Rotation on the Cooldowns bar; Utility and Defences spells, trinkets and one healing and one mana potion on the Utility bar. Spells are looked up by name and each is added once, when first known (`ForeverTweaksDB.euiCdm`).
- EllesmereUI: the game's Cooldown Manager is no longer turned off while EllesmereUI's Cooldown Manager is loaded, and the minimap coordinates and FPS line are skipped while EllesmereUI's Minimap is loaded.

- Windup's minimap button joins the wrapped buttons (Leatrix Plus collapses it with the others).

- UI modes, `/ftui standard | immersive | competitive`, per character: Standard, or GW2 UI with Darens' "GW2 immersive" / "GW2 Competive" profiles (`GW2Profiles.lua`), imported once as "FT GW2 Immersive" / "FT GW2 Competitive" and made active at login before GW2 UI builds its frames. GW2 UI's party/raid frames, bags, minimap, quest tracker and XP bar are off (Danders, Bagnon, Leatrix Plus, Questie/Polestar, SmoothExperienceBar keep those jobs), PlateSCT counts as a combat text addon, the target frame is at BOTTOM +340, 335 in all modes, and in competitive the health globe takes the player frame's spot. GW2 UI is switched off on characters not in a GW2 mode.
- No games on flights, every login: Bejeweled auto-open and new game on flight off, JewelDoku flight open mode off, MekkaBoy auto-open off, Polestar arcade card off. Bejeweled's saved game is cleared (a continued game comes back with an empty board on Forever).
- Removed one-time setups that have run: CraftBuddy setup, Danders party layout (`df*`), PallyPower blessings and options (`pp*`), Arc Auras import and its tweaks (`arcPaladin`, `arcTweak*`; `ArcPaladin.lua` parked), CDTL3 first setup and look (the every-login profile switch stays), PlateSCT attribution, Polestar map pin, MF Nameplates profile and looks, Judge Cycle and Weightstone bar placement (the macros are still created when missing).
- Removed `/ftparty` (Blizzard party frames; Danders draws the party), the Follow The Arrow arrow and the Follow The Arrow, Weather Forecast and Happy Camper minimap wraps (those addons are parked).

- CDTL3's minimap button joins the wrapped buttons: re-registered with LibDBIcon so Leatrix Plus collapses it with the others; clicks (left, right, Shift, Alt) go to the original.

- CDTL3: Ruzangrad is switched back to "Ruzangrad - Paladin" every login (Forever's character key changes between sessions, so CDTL3 could start on Default). Look, once (`cdtl3b`): lane hidden out of combat, no fill, faint black track, no Ready/% texts; Ready 1 without its grey box and border.
- ForeverRecipes "DE value" and "Disenchant possibilities" tooltip lines off on Ruzangrad, back on for other characters (its switches are account-wide; `ForeverTweaksDB.frDEOff`).

- Weightstone macro: worst stone first (Rough, Coarse, Heavy, Solid, Dense) to use up old stones; it used the best first.

- CDTL3 (Cooldown Timeline 3) for Ruzangrad, once (`ForeverTweaksDB.cdtl3`): profile "Ruzangrad - Paladin"; one lane of spells and items up to 2:00 at (0, -380) between the Arc Auras stack and action bar 3, dimmed out of combat; buffs and debuffs hidden (Arc Auras shows them); lanes 2-3, bar frames and Ready 2-3 off; Ready 1 at (250, -380) growing up; frames locked. A reload popup follows.

- Arc Auras (arcTweak10): the Paladin stack moves 115 up, its top row (Debuffs, -140) just under the character. The player and target frames move level with the stack's middle (BOTTOM -/+340, 335), saved once into the Edit Mode layout; `/ftlayout` uses the same spots.
- Perf log: the profiler is read every 60 s and logout saves the last good reading; read at logout only, every addon's row was empty.

- CraftBuddy macro: an account macro "CraftBuddy" (`/craftbuddy`, Blacksmithing icon) is created at login when missing.
- CraftBuddy, once (`ForeverTweaksDB.craftBuddy`): English and the Classic look, and off what other addons already do: auto-repair and junk selling (Leatrix Plus), node glows (Lueur), the info bar (CHUD's spot) and the minimap button bin. A reload popup follows for the look. CraftBuddy is an OptionalDep so its saved tables exist first.
- Arc Auras (arcTweak8): "Main Hand Enchant" glows red while the weapon has no enchant, like the missing auras. The grey "Missing Enchant" icon it first added under "P: Missing Buffs" is removed again (arcTweak9).
- Weightstone macro: uses the best weightstone in the bags (Dense, Solid, Heavy, Coarse), Rough only once those run out; rewritten out of combat when the bags change.
- Polestar map pin: Polestar's "Blizzard waypoint" is turned on once (`ForeverTweaksDB.polestarPin`), so CHUD's compass shows the guide's goal as its tracked marker.
- Perf log: at logout every loaded addon's profiler numbers for the session (average, peak, frames over 1/5/10/50/100/500 ms) are saved to `ForeverTweaksDB.perfLog`, last 5 sessions, for performance audits with the game closed.
- `/ftlayout`: the stance (aura) bar is vertical, one column left of bars 2 and 3 (BOTTOM -287, 66).
- PallyPower, once per profile (`ppOpts2`, replacing `ppOpts`): aura and Righteous Fury/seal rows back on, panel hidden when not in a group, Auto Buff "Buff Duration" on.
- PallyPower panel trimmed once per profile (`ppOpts`): aura row and Righteous Fury/seal row off, Auto Buff "Buff Duration" on (only players missing a blessing or under 4 min).
- PallyPower class blessings set once per paladin (`ppSetup`): Might for Warriors and Rogues; Wisdom for Priests, Hunters, Mages and Shamans; Kings for Druids, Paladins and Warlocks (Wisdom/Might until Kings is known).
- Arc "P: Utility" 8 lower, y -391 (`arcTweak7`), clear of the lowered swing bar.
- Arc swing bar 4 lower, y -357 (`arcTweak6`); the Rotation icons overlapped it.
- PlateSCT open-world attribution set to "balanced" once (`sctBalanced`), so fewer allies' hits count as yours.
- Danders column 16 higher, center -400, -72 (`dfUp`).
- Arc Auras Paladin stack condensed and moved down so "P: Items and aura" sits just above action bar 3 (`arcTweak5`): Debuffs -255, Buffs and Defences -293, Rotation -332, swing -353, Utility -383, Items -420.
- Danders fix, once (`dfFix`): the column position is written to `party.position` and the text to the Text Designer "Party" preset (health element off, name in Friz Quadrata 11 pt, 12 letters), where this Danders version reads them; a popup offers the reload.
- MF "MF Forever" enemy bars widened to 170 x 12 (`mfWide`); names ran into the level text.
- Danders column further left (center -400, -88) clear of the portrait, health numbers off, your own buffs shown (`dfLook`).
- MF "MF Forever": name and level above the bar, elite dragon beside the level, level box off (`mfAbove`); they overlapped on the 10 px bar.
- Danders names and health numbers in Friz Quadrata TT, the player frame font, once (`dfFont`).
- Danders party column moved just above the player frame (center -340, -95) and widened to 90 with 11 pt names up to 12 letters, once (`dfPos`); it sat in the screen center over the action bars.
- MF Nameplates: switched to the flat "MF Forever" profile instead (`mfProfile` = "MF Forever"); "WoW Forever Style" stays saved as it was. "MF Forever" gets the clean look plus a minimal, Threat Plates-like pass once (`mfMinimal`): 120 x 10 bars, MF Crisp texture, 1 px black border, no health or quest progress text, 16 px quest icon just right of the bar.
- MF Nameplates: switched once to its square "WoW Forever Style" profile (`mfProfile`; "MF Forever" had rounded corners and the quest icon over the bar), and the clean look is applied once per profile (`mfClean`): Blizzard colors and texture, square corners, no quest recoloring, no animation, gloss, wash or target box, Friz Quadrata, small target arrows. Replaces the `mfLook` passes.
- Arc "P: Items and aura" alignment right to center (`arcTweak4`), so the icons that show stay centered.
- MF Nameplates third pass (`mfLook3`): Blizzard reaction colors and status bar texture, quest recoloring off, Friz Quadrata for all text, smaller target arrows.
- The game's own swing bar off every login (`showSwingTimer` 0); Arc Auras keeps its swing bar.
- MF Nameplates second pass (`mfLook2`): deeper hostile, neutral and quest colors; no yellow box round the target (arrows stay).
- Arc "P: Items and aura" centered under "P: Utility" at y -305 (`arcTweak3`); it overlapped Utility's Hammer of Justice.
- A map waypoint (Follow The Arrow) is super-tracked again whenever nothing else is, checked every 2 s, so WaypointUI's floating marker shows.
- Arc Auras Paladin layout, once (`ForeverTweaksDB.arcTweak`): "P: Items and aura" moves under the swing bar; every group and bar except "P: Missing Buffs" loads only in combat.
- Game Cooldown Manager off every login (`cooldownViewerEnabled` 0); Arc Auras shows the cooldowns.
- MF Nameplates crisper, once (`ForeverTweaksDB.mfLook`): no health drain animation, no gradient or target wash, target arrows left and right instead of a glow.
- `/ftlayout` places the player and target frames level with the Arc Auras swing bar (BOTTOM -340/+340, 250).

- Arc Auras "Emity: Paladin" layout (`ArcPaladin.lua`) imported once (`ForeverTweaksDB.arcPaladin`) through `ArcAurasForeverTweaks`, a namespace hook that `Update-ForeverAddons.ps1` patches into Arc Auras. Its cast bar and mana bar are deleted; a popup offers the reload that draws it.
- `/ftlayout` no longer positions BetterSwingTimer (parked; Arc Auras has the swing bar).

- Danders Frames party layout applied once per Danders profile (`ForeverTweaksDB.dfSetup`): vertical 72 x 72, Tank > Healer > Melee > Ranged with you last, class colors, no icons or auras, hidden when solo. Replaces the Blizzard party frames that `/ftparty` sets up.

- New account macro Weightstone (weightstone icon): applies Rough Weightstone to the main hand; placed once per Paladin on the first empty action button.

- Minimap: the game's player coordinates turned on (`minimapShowPlayerCoords`) and an FPS line under them, replacing EnhanceQoL's minimap stats.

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
