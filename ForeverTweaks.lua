-- ForeverTweaks (formerly QuestFilter): personal tweaks for WoW Forever. See README.md.
-- /ft lists the commands.
SLASH_FOREVERTWEAKS1 = "/ft"
SlashCmdList.FOREVERTWEAKS = function()
  for _, line in ipairs({
    "/ftquests (/qf) - quest automation on or off",
    "/ftlayout (/qflayout) - re-apply the HUD layout",
    "/ftparty (/qfparty) - re-apply the party frame layout",
    "/ftdump (/qfdump) - dump Edit Mode systems for layout work",
    "/ftperf - addons with the most slow frames (stutter hunting)",
  }) do print("|cff99e6f2ForeverTweaks|r " .. line) end
end

-- /ftperf (2026-11-11): the 8 loaded addons with the most frames over 10 ms this session, from the game's own profiler.
SLASH_FTPERF1 = "/ftperf"
SlashCmdList.FTPERF = function()
  local P, M = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric
  if not (P and P.GetAddOnMetric and M) or (P.IsEnabled and not P.IsEnabled()) then
    print("|cff99e6f2ForeverTweaks|r the game's addon profiler is off")
    return
  end
  local function num(name, metric)
    local ok, v = pcall(P.GetAddOnMetric, name, M[metric])
    return (ok and type(v) == "number" and not (issecretvalue and issecretvalue(v))) and v or 0
  end
  local t = {}
  for i = 1, C_AddOns.GetNumAddOns() do
    local name = C_AddOns.GetAddOnInfo(i)
    if C_AddOns.IsAddOnLoaded(i) then
      t[#t + 1] = { name, num(name, "CountTimeOver10Ms"), num(name, "CountTimeOver5Ms"), num(name, "PeakTime"), num(name, "RecentAverageTime") }
    end
  end
  table.sort(t, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[3] > b[3] end)
  print("|cff99e6f2ForeverTweaks|r addon: frames >10 ms / >5 ms, peak ms, recent avg ms")
  for i = 1, math.min(8, #t) do
    local e = t[i]
    print(("  %s: %d / %d, %.1f, %.2f"):format(e[1], e[2], e[3], e[4], e[5]))
  end
  -- Memory: a big Lua heap makes each garbage-collection step slower, wherever it lands.
  UpdateAddOnMemoryUsage()
  local m, total = {}, 0
  for _, e in ipairs(t) do
    local kb = GetAddOnMemoryUsage(e[1]) or 0
    total = total + kb
    m[#m + 1] = { e[1], kb }
  end
  table.sort(m, function(a, b) return a[2] > b[2] end)
  print(("|cff99e6f2ForeverTweaks|r memory: %.0f MB in addons, %.0f MB Lua heap"):format(total / 1024, collectgarbage("count") / 1024))
  for i = 1, math.min(8, #m) do print(("  %s: %.1f MB"):format(m[i][1], m[i][2] / 1024)) end
end
-- Vanilla quests (ID in ForeverTweaksVanilla) are accepted and turned in automatically.
-- Everything else opens normally. Hold Shift at the NPC to handle a quest by hand.
local f = CreateFrame("Frame")

local function on()
  return ForeverTweaksDB.enabled and not IsShiftKeyDown()
end

local function vanilla(id)
  return id and id > 0 and ForeverTweaksVanilla[id]
end

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("GOSSIP_SHOW")
f:RegisterEvent("QUEST_GREETING")
f:RegisterEvent("QUEST_DETAIL")
f:RegisterEvent("QUEST_PROGRESS")
f:RegisterEvent("QUEST_COMPLETE")

f:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" then
    if arg == "ForeverTweaks" then
      ForeverTweaksDB = ForeverTweaksDB or { enabled = true }
    end
    return
  end
  if not on() then return end

  if event == "GOSSIP_SHOW" then
    -- Turn in finished vanilla quests first, then pick up new vanilla ones.
    for _, q in ipairs(C_GossipInfo.GetActiveQuests()) do
      if q.isComplete and vanilla(q.questID) then
        C_GossipInfo.SelectActiveQuest(q.questID)
        return
      end
    end
    for _, q in ipairs(C_GossipInfo.GetAvailableQuests()) do
      if vanilla(q.questID) then
        C_GossipInfo.SelectAvailableQuest(q.questID)
        return
      end
    end
  elseif event == "QUEST_GREETING" then
    -- NPCs with several quests and no gossip text (e.g. Gryan Stoutmantle) use the greeting panel.
    -- Without a quest ID here, a quest is opened and the detail/progress step checks it is vanilla.
    for i = 1, GetNumActiveQuests() do
      local _, isComplete = GetActiveTitle(i)
      local id = GetActiveQuestID and GetActiveQuestID(i)
      if isComplete and (not id or vanilla(id)) then
        SelectActiveQuest(i)
        return
      end
    end
    for i = 1, GetNumAvailableQuests() do
      local id = select(5, GetAvailableQuestInfo(i))
      if not id or vanilla(id) then
        SelectAvailableQuest(i)
        return
      end
    end
  elseif vanilla(GetQuestID()) then
    if event == "QUEST_DETAIL" then
      AcceptQuest()
    elseif event == "QUEST_PROGRESS" and IsQuestCompletable() then
      CompleteQuest()
    elseif event == "QUEST_COMPLETE" and GetNumQuestChoices() <= 1 then
      -- Reward choices are left to you.
      GetQuestReward(GetNumQuestChoices())
    end
  end
end)

-- The old /qf alias was dropped (2026-11-07): Queston Forever uses /qf.
SLASH_QUESTFILTER1 = "/ftquests"
SlashCmdList.QUESTFILTER = function()
  ForeverTweaksDB.enabled = not ForeverTweaksDB.enabled
  print("ForeverTweaks quest automation " .. (ForeverTweaksDB.enabled and "on" or "off"))
end

-- One-time macro restore (2026-11-04): creates any missing launch macros as account macros. Safe to delete afterwards.
local MACROS = {
  { "Big Plates", 132150, "/run SetCVar(\"nameplateMinScale\",1) SetCVar(\"nameplateMaxScale\",1) SetCVar(\"nameplateSelectedScale\",1.3) print(\"Plates:\", GetCVar(\"nameplateMinScale\"), GetCVar(\"nameplateMaxScale\"), GetCVar(\"nameplateSelectedScale\"))" },
  { "Big Chat", 133471, "/run for i=1,NUM_CHAT_WINDOWS do local f=_G[\"ChatFrame\"..i] if f then FCF_SetChatWindowFontSize(nil,f,16) end end print(\"Chat font: 16\")" },
  { "Attack", 1109508, "#showtooltip Attack\n/startattack" },
  { "HS Downrank", 135891, "#showtooltip\n/startattack\n/cast [mod:ctrl] Holy Strike(Rank 1); Holy Strike(Rank 2)" },
  { "Seal Downrank", 135924, "#showtooltip\n/startattack\n/cast [mod:ctrl] Seal of the Crusader(Rank 1); Seal of the Crusader(Rank 1)" },
  { "Judge Twist", 135959, "#showtooltip Judgement\n/startattack\n/cast Judgement\n/cast [mod:ctrl] Seal of the Crusader; [mod:shift] Seal of Righteousness;" },
  { "Heal Self", 135920, "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead][mod:shift,help,nodead][mod:shift,@player] Flash of Light; [@mouseover,help,nodead][help,nodead][@player] Holy Light" },
  { "HoJ Stop", 135963, "#showtooltip Hammer of Justice\n/stopcasting\n/cast [@mouseover,harm,nodead][] Hammer of Justice" },
  { "Blessing", 135906, "#showtooltip\n/cast [mod:shift,@mouseover,help,nodead][mod:shift,help][mod:shift,@player] Blessing of Kings; [mod:ctrl,@mouseover,help,nodead][mod:ctrl,help][mod:ctrl,@player] Blessing of Wisdom; [@mouseover,help,nodead][help][@player] Blessing of Might" },
  { "RF Toggle", 135962, "#showtooltip Righteous Fury\n/cancelaura [mod:shift] Righteous Fury\n/cast [nomod] Righteous Fury" },
  { "Bubble Hearth", 134414, "#showtooltip Hearthstone\n/cast Divine Shield\n/cast Divine Protection\n/use Hearthstone" },
  { "Heal Pot", 134831, "#showtooltip\n/use Major Healing Potion\n/use Superior Healing Potion\n/use Greater Healing Potion\n/use Healing Potion\n/use Lesser Healing Potion\n/use Minor Healing Potion" },
  { "Sit", 132930, "/sit" },
  { "Healthstone", 135230,"#showtooltip\n/use Major Healthstone\n/use Greater Healthstone\n/use Healthstone\n/use Lesser Healthstone\n/use Minor Healthstone" },
}
local seed = CreateFrame("Frame")
seed:RegisterEvent("PLAYER_LOGIN")
seed:SetScript("OnEvent", function()
  C_Timer.After(3, function()
    if InCombatLockdown() then print("ForeverTweaks: in combat, /reload later to restore macros") return end
    local made, had = 0, 0
    for _, m in ipairs(MACROS) do
      if GetMacroIndexByName(m[1]) == 0 then
        local ok, err = pcall(CreateMacro, m[1], m[2], m[3], false)
        if ok then made = made + 1 else print("ForeverTweaks: could not create macro " .. m[1] .. ": " .. tostring(err)) end
      else
        had = had + 1
        local ok, err = pcall(EditMacro, GetMacroIndexByName(m[1]), nil, m[2])
        if not ok then print("ForeverTweaks: could not set icon on " .. m[1] .. ": " .. tostring(err)) end
      end
    end
    local fta = GetMacroIndexByName("FTA Target") if fta > 0 then pcall(EditMacro, fta, nil, 134442) end
    print("ForeverTweaks macros: " .. made .. " created, " .. had .. " already there")
  end)
end)

-- Widsith, Pally Seal Cooldowns and One Key Fishing use custom minimap buttons that Leatrix Plus cannot hide.
-- Re-register them as standard LibDBIcon buttons (Leatrix shows those on hover) and hide the originals.
local WRAP = {
  { "WidsithRecordingIcon", "Widsith", "Interface\\AddOns\\Widsith\\media\\flame" },
  { "PallySealCooldownsMinimapButton", "Pally Seals", "Interface\\Icons\\Spell_Holy_SealOfMight" },
  { "OneKeyFishingMinimapButton", "One Key Fishing", "Interface\\Icons\\Trade_Fishing" },
  { "QuestonMinimapButton", "Queston", "Interface\\AddOns\\QuestonForever\\Media\\Queston-Q-Round-Active.png" },
  { "MailworthyMinimapButton", "Mailworthy", "Interface\\AddOns\\Mailworthy\\Textures\\Icon" },
  { "MekkaBoyMinimapButton", "MekkaBoy", "Interface\\AddOns\\MekkaBoy\\Art\\icon.tga" },
  -- LootGoblin's button has no global name: find it among the Minimap children by the fields it sets
  { function()
      for _, c in ipairs({ Minimap:GetChildren() }) do
        if not (c.IsForbidden and c:IsForbidden()) and c.minimapAngle ~= nil and c.highlight and c.mask and c.border then return c end
      end
    end, "LootGoblin", "Interface\\AddOns\\LootGoblin\\Brand.tga", { 0.27, 0.77, 0.065, 0.565 } },
}
local wrap = CreateFrame("Frame")
wrap:RegisterEvent("PLAYER_LOGIN")
wrap:SetScript("OnEvent", function()
  C_Timer.After(5, function()
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    local icon = LibStub and LibStub("LibDBIcon-1.0", true)
    if not ldb or not icon then return end
    ForeverTweaksDB.icons = ForeverTweaksDB.icons or {}
    for _, w in ipairs(WRAP) do
      local orig = type(w[1]) == "function" and w[1]() or _G[w[1]]
      if orig and not icon:IsRegistered("QF_" .. w[2]) then
        local obj = ldb:NewDataObject("QF_" .. w[2], {
          type = "launcher", label = w[2], icon = w[3], iconCoords = w[4],
          OnClick = function(_, btn) orig:Click(btn) end,
          OnTooltipShow = function(tip) tip:AddLine(w[2]) end,
        })
        ForeverTweaksDB.icons[w[2]] = ForeverTweaksDB.icons[w[2]] or {}
        icon:Register("QF_" .. w[2], obj, ForeverTweaksDB.icons[w[2]])
        orig:Hide()
        orig:HookScript("OnShow", orig.Hide)
      end
    end
  end)
end)

-- Waypoint UI (2026-11-06): off-screen navigator marker sits far out near the screen edge instead of
-- hugging the character (fixed radius, not tied to camera zoom). Runs once; change later in its settings.
local wpuiNav = CreateFrame("Frame")
wpuiNav:RegisterEvent("PLAYER_LOGIN")
wpuiNav:SetScript("OnEvent", function()
  if not WaypointDB_Global or ForeverTweaksDB.wpuiNav then return end
  WaypointDB_Global.NavigatorDynamicDistance = false
  WaypointDB_Global.NavigatorDistance = 3
  ForeverTweaksDB.wpuiNav = true
end)

-- Queston Forever (2026-11-07): tracking only, Follow The Arrow does the navigating. Selecting a quest in
-- Queston no longer sets a waypoint or super-tracks the quest, so FTA's waypoint arrow is never replaced.
-- Runs once; change later in /qf > Navigation and addons.
local questonSetup = CreateFrame("Frame")
questonSetup:RegisterEvent("PLAYER_LOGIN")
questonSetup:SetScript("OnEvent", function()
  if ForeverTweaksDB.questonSetup then return end
  C_Timer.After(3, function()
    local q = _G.QuestonForever
    if not (q and type(q.db) == "table" and type(q.db.integrations) == "table") then return end
    q.db.integrations.waypointOnFocus = false
    q.db.integrations.waypointOnAutoFocus = false
    q.db.integrations.nativeQuestSelection = "never"
    ForeverTweaksDB.questonSetup = true
  end)
end)

-- Queston Forever (2026-11-10): the minimap keeps only turn-in pins. Objective dots and available-quest
-- marks buried the gathering nodes; they stay on the world map. Runs once; change in /qf > Map.
local questonMinimap = CreateFrame("Frame")
questonMinimap:RegisterEvent("PLAYER_LOGIN")
questonMinimap:SetScript("OnEvent", function()
  if ForeverTweaksDB.questonMinimap then return end
  C_Timer.After(3, function()
    local q = _G.QuestonForever
    if not (q and type(q.db) == "table" and type(q.db.map) == "table") then return end
    q.db.map.objectivesMinimap = false
    q.db.map.availableMinimap = false
    local pins = q.modules and q.modules.MapPins
    if pins and pins.Rebuild then pcall(pins.Rebuild, pins) end
    ForeverTweaksDB.questonMinimap = true
  end)
end)

-- Queston Forever (2026-11-10): its plate mark sits beside Blizzard's (hidden, wider) health bar, so with
-- Threat Plates it floated far right of the visible bar. Anchor it to Threat Plates' bar instead.
local questonMarks = CreateFrame("Frame")
questonMarks:RegisterEvent("PLAYER_LOGIN")
questonMarks:SetScript("OnEvent", function()
  local q = _G.QuestonForever
  local marks = q and q.PlateMarks
  if not (marks and marks.Anchor) then return end
  local orig = marks.Anchor
  marks.Anchor = function(self, mark, plate, width)
    local side = q.db and q.db.plateMarks and q.db.plateMarks.side or "right"
    local tp = plate and rawget(plate, "TPFrame")
    local bar = tp and tp.visual and tp.visual.healthbar
    if side ~= "right" or not (bar and bar:IsShown()) then return orig(self, mark, plate, width) end
    mark:ClearAllPoints()
    mark:SetPoint("LEFT", bar, "RIGHT", width / 2 + 4, 0)
  end
end)

-- Instance-only addons (2026-11-11): AbilityTimeline is LoadOnDemand (its .toc is patched by Update-ForeverAddons.ps1)
-- and loaded here on entering a dungeon or raid, so it costs nothing while leveling in the open world.
local INSTANCE_ADDONS = { "AbilityTimeline" }
local instanceLoad = CreateFrame("Frame")
instanceLoad:RegisterEvent("PLAYER_ENTERING_WORLD")
instanceLoad:SetScript("OnEvent", function()
  local inInstance, kind = IsInInstance()
  if not (inInstance and (kind == "party" or kind == "raid")) then return end
  for _, name in ipairs(INSTANCE_ADDONS) do
    if not C_AddOns.IsAddOnLoaded(name) then
      local ok, why = C_AddOns.LoadAddOn(name)
      if not ok then print("|cff99e6f2ForeverTweaks|r could not load " .. name .. ": " .. tostring(why)) end
    end
  end
end)

-- Magic Eraser (2026-11-11): Auto-Vend off (Leatrix Plus already sells grays at merchants), no login chat line.
-- The minimap button and one-click erase stay. Change later in its options (Shift + Right-click the button).
local meSetup = CreateFrame("Frame")
meSetup:RegisterEvent("PLAYER_LOGIN")
meSetup:SetScript("OnEvent", function()
  if ForeverTweaksDB.magicEraserSetup then return end
  C_Timer.After(3, function()
    local aceDB = LibStub and LibStub("AceDB-3.0", true)
    for d in pairs(aceDB and aceDB.db_registry or {}) do
      if MagicEraserDB ~= nil and d.sv == MagicEraserDB then
        d.profile.autoVendEnabled = false
        d.profile.showWelcome = false
        ForeverTweaksDB.magicEraserSetup = true
      end
    end
  end)
end)

-- Threat Plates (2026-11-07): every nameplate 20% smaller (unit-type and threat scales) and no name of the
-- cast's target under the cast bar. Runs once, right after Threat Plates creates its database (before it
-- builds any plate). Change later in /tptp.
local tpSetup = CreateFrame("Frame")
tpSetup:RegisterEvent("ADDON_LOADED")
tpSetup:SetScript("OnEvent", function(self, _, name)
  if name ~= "TidyPlates_ThreatPlates" then return end
  self:UnregisterEvent("ADDON_LOADED")
  local function apply()
    if type(ForeverTweaksDB) ~= "table" or (ForeverTweaksDB.tpSetup and ForeverTweaksDB.tpQuestOff and ForeverTweaksDB.tpQuestOn) then return end
    local aceDB = LibStub and LibStub("AceDB-3.0", true)
    local db
    for d in pairs(aceDB and aceDB.db_registry or {}) do if d.sv == ThreatPlatesDB then db = d end end
    if not db then return end
    local p = db.profile
    -- 2026-11-10: Queston Forever marks quest mobs on the plate; Threat Plates' own quest icon doubled it.
    if not ForeverTweaksDB.tpQuestOff then
      p.questWidget.ON = false
      ForeverTweaksDB.tpQuestOff = true
    end
    -- 2026-11-13: Queston is parked, so Threat Plates' quest icon marks quest mobs again.
    if not ForeverTweaksDB.tpQuestOn then
      p.questWidget.ON = true
      ForeverTweaksDB.tpQuestOn = true
    end
    if ForeverTweaksDB.tpSetup then return end
    -- Explicit keys: AceDB serves unchanged defaults through a metatable, so pairs() would miss them.
    -- Target/NonTarget/NoTarget are offsets added to these, so they stay.
    local s = p.nameplate.scale
    for _, k in ipairs({ "Totem", "Marked", "CastingUnit", "CastingEnemyUnit", "MouseoverUnit", "FriendlyPlayer",
        "FriendlyNPC", "Neutral", "EnemyPlayer", "EnemyNPC", "Elite", "Boss", "Guardian", "Pet", "Minus", "Tapped" }) do
      if type(s[k]) == "number" then s[k] = s[k] * 0.8 end
    end
    for role, keys in pairs({ dps = { "LOW", "MEDIUM", "HIGH" }, tank = { "LOW", "MEDIUM", "HIGH", "OFFTANK" } }) do
      local t = p.threat[role].scale
      for _, k in ipairs(keys) do if type(t[k]) == "number" then t[k] = t[k] * 0.8 end end
    end
    p.settings.castbar.CastTarget.Show = false
    ForeverTweaksDB.tpSetup = true
  end
  if ThreatPlatesDB ~= nil then apply() end
  if TidyPlatesThreat then hooksecurefunc(TidyPlatesThreat, "OnInitialize", apply) end
end)

-- ItemRack Universal (2026-11-07): cooldown numbers on its buttons and set names in item tooltips.
-- Runs once, after ItemRack's own PLAYER_LOGIN setup; change later in /itemrack options.
local itemRackSetup = CreateFrame("Frame")
itemRackSetup:RegisterEvent("PLAYER_LOGIN")
itemRackSetup:SetScript("OnEvent", function()
  if ForeverTweaksDB.itemRackSetup then return end
  C_Timer.After(3, function()
    if type(ItemRackSettings) ~= "table" then return end
    ItemRackSettings.CooldownCount = "ON"
    ItemRackSettings.ShowSetInTooltip = "ON"
    ForeverTweaksDB.itemRackSetup = true
  end)
end)

-- One Key Fishing back as the only fishing addon (2026-11-05, Stand and Fish parked): K = fishing action,
-- Shift-K = fishing mode, its lures / container opening / indicator back on. Removes Stand and Fish's
-- "Fish Button" macro and its action-bar slot. Runs once per character.
local okfBack = CreateFrame("Frame")
okfBack:RegisterEvent("PLAYER_LOGIN")
okfBack:SetScript("OnEvent", function()
  C_Timer.After(6, function()
    if not C_AddOns.IsAddOnLoaded("OneKeyFishing") then return end
    local me = UnitName("player") .. "-" .. GetRealmName()
    ForeverTweaksDB.okfBack = ForeverTweaksDB.okfBack or {}
    if ForeverTweaksDB.okfBack[me] then return end
    if InCombatLockdown() then print("ForeverTweaks: in combat, /reload later to set One Key Fishing keys") return end
    local idx = GetMacroIndexByName("Fish Button")
    if idx > 0 then
      for slot = 1, 180 do
        local kind, id = GetActionInfo(slot)
        if kind == "macro" and id == idx then PickupAction(slot) ClearCursor() end
      end
      DeleteMacro(idx)
    end
    SetBinding("CTRL-ALT-K")
    SetBinding("K", "ONEKEYFISHING_ACTION")
    SetBinding("SHIFT-K", "ONEKEYFISHING_TOGGLE")
    SaveBindings(GetCurrentBindingSet())
    local s = OneKeyFishingDB and OneKeyFishingDB.settings
    if s then s.lure, s.openContainers, s.indicator = true, true, true end
    ForeverTweaksDB.okfBack[me] = true
    print("ForeverTweaks: One Key Fishing on K (Shift-K = fishing mode)")
  end)
end)

-- Stacked action bars (2026-11-05): bar 2 (bottom left) right above the main bar, bar 3 (bottom right) above bar 2,
-- each one row of 12, centred, like the retail layout. Runs once for the active custom Edit Mode layout.
local stack = CreateFrame("Frame")
stack:RegisterEvent("PLAYER_LOGIN")
stack:SetScript("OnEvent", function()
  C_Timer.After(4, function()
    if ForeverTweaksDB.barsStacked or InCombatLockdown() then return end
    local ok, err = pcall(function()
      local AB, IDX = Enum.EditModeSystem.ActionBar, Enum.EditModeActionBarSystemIndices
      local S = Enum.EditModeActionBarSetting
      local info = C_EditMode.GetLayouts()
      -- activeLayout counts the preset layouts first; GetLayouts().layouts holds only custom ones
      local presets = EditModePresetLayoutManager and #EditModePresetLayoutManager:GetCopyOfPresetLayouts() or 2
      local layout = info.layouts[info.activeLayout - presets]
      if not layout then print("ForeverTweaks: active Edit Mode layout is a preset; copy it to a custom layout to stack bars") return end
      local function frameName(index)
        local f = EditModeManagerFrame:GetRegisteredSystemFrame(AB, index)
        return f and f:GetName()
      end
      local below = { [IDX.Bar2] = frameName(IDX.MainBar), [IDX.Bar3] = frameName(IDX.Bar2) }
      for _, sys in ipairs(layout.systems) do
        if sys.system == AB and below[sys.systemIndex] then
          sys.isInDefaultPosition = false
          sys.anchorInfo = { point = "BOTTOM", relativeTo = below[sys.systemIndex], relativePoint = "TOP", offsetX = 0, offsetY = 2 }
          for _, s in ipairs(sys.settings) do
            if s.setting == S.Orientation then s.value = 0 end -- horizontal
            if s.setting == S.NumRows then s.value = 1 end
            if s.setting == S.NumIcons then s.value = 12 end
          end
        end
      end
      C_EditMode.SaveLayouts(info)
    end)
    if ok then
      ForeverTweaksDB.barsStacked = true
      print("ForeverTweaks: action bars 2 and 3 stacked above the main bar. /reload to see it.")
    else
      print("ForeverTweaks: could not stack action bars: " .. tostring(err))
    end
  end)
end)

-- /qfdump (2026-11-05): records Edit Mode systems, their settings enums and visible frames near the screen
-- centre into ForeverTweaksDB.dump, so the HUD layout can be set by code. /reload afterwards to write it to disk.
SLASH_QFDUMP1 = "/ftdump"
SLASH_QFDUMP2 = "/qfdump"
SlashCmdList.QFDUMP = function()
  local d = { systems = {}, enums = {}, frames = {}, screen = { UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale() } }
  for k, v in pairs(Enum) do
    if type(k) == "string" and k:find("^EditMode") then
      local t = {}
      for n, x in pairs(v) do t[n] = x end
      d.enums[k] = t
    end
  end
  for _, f in ipairs(EditModeManagerFrame.registeredSystemFrames or {}) do
    local p, rel, rp, x, y = f:GetPoint(1)
    d.systems[#d.systems + 1] = {
      system = f.system, index = f.systemIndex, name = f:GetName(),
      label = f.GetSystemName and f:GetSystemName() or nil, shown = f:IsShown(),
      point = { p, rel and rel.GetName and rel:GetName() or tostring(rel), rp, x, y },
      center = { f:GetCenter() }, size = { f:GetSize() },
    }
  end
  for _, f in ipairs({ UIParent:GetChildren() }) do
    if not (f.IsForbidden and f:IsForbidden()) then
      pcall(function()
        local name = f:GetName()
        if name and f:IsVisible() and f:GetCenter() then
          local x, y = f:GetCenter()
          local w, h = f:GetSize()
          if w < 900 and h < 400 then
            d.frames[#d.frames + 1] = { name = name, center = { x, y }, size = { w, h }, strata = f:GetFrameStrata() }
          end
        end
      end)
    end
  end
  ForeverTweaksDB.dump = d
  print("ForeverTweaks: dump saved (" .. #d.systems .. " systems, " .. #d.frames .. " frames). /reload to write it.")
end

-- /qflayout (2026-11-05): HUD layout by code. Centred stack from the bottom: XP bar, Action Bar 1, 2, 3.
-- Bar art off. Swing timer and seal bar right above the stack, stance bar left of bar 3. Positions are in UIParent units (screen is about 2133 x 1200). /reload afterwards.
SLASH_QFLAYOUT1 = "/ftlayout"
SLASH_QFLAYOUT2 = "/qflayout"
SlashCmdList.QFLAYOUT = function()
  if InCombatLockdown() then print("ForeverTweaks: leave combat first") return end
  local M, AB, IDX, S = EditModeManagerFrame, Enum.EditModeSystem.ActionBar, Enum.EditModeActionBarSystemIndices, Enum.EditModeActionBarSetting
  local function step(label, fn)
    local ok, err = pcall(fn)
    print("ForeverTweaks layout: " .. label .. (ok and " ok" or (" FAILED: " .. tostring(err))))
  end
  local function place(f, point, x, y)
    f:ClearAllPoints()
    f:SetPoint(point, UIParent, point, x, y)
    M:OnSystemPositionChange(f)
  end
  local BAR_H, GAP = 45, 2
  step("edit mode", function() ShowUIPanel(M) end)
  step("xp bar", function() place(M:GetRegisteredSystemFrame(Enum.EditModeSystem.StatusTrackingBar, 1), "BOTTOM", 0, 0) end)
  local bars = { { IDX.MainBar, 19 }, { IDX.Bar2, 19 + BAR_H + GAP }, { IDX.Bar3, 19 + 2 * (BAR_H + GAP) } }
  for _, b in ipairs(bars) do
    step("action bar " .. b[1], function()
      local f = M:GetRegisteredSystemFrame(AB, b[1])
      M:OnSystemSettingChange(f, S.Orientation, 0)
      M:OnSystemSettingChange(f, S.NumRows, 1)
      M:OnSystemSettingChange(f, S.NumIcons, 12)
      if b[1] == IDX.MainBar then
        M:OnSystemSettingChange(f, S.HideBarArt, 1)
        M:OnSystemSettingChange(f, S.HideBarScrolling, 1)
      else
        M:OnSystemSettingChange(f, S.AlwaysShowButtons, 1)
      end
      place(f, "BOTTOM", 0, b[2])
    end)
  end
  step("stance bar", function() place(M:GetRegisteredSystemFrame(AB, IDX.StanceBar), "BOTTOM", -301, 19 + 2 * (BAR_H + GAP)) end)
  step("save", function() M:SaveLayoutChanges() end)
  step("close edit mode", function() HideUIPanel(M) end)

  -- Addon frames: saved positions, applied by each addon on /reload. CENTER offsets; screen bottom is -600.
  step("BetterSwingTimer", function() BetterSwingTimerDB.point, BetterSwingTimerDB.offsetX, BetterSwingTimerDB.offsetY = "CENTER", 0, -425 end)
  step("Pally Seal Cooldowns", function() PallySealCooldownsDB.x, PallySealCooldownsDB.y = 0, -375 end)
  print("ForeverTweaks layout: done, /reload to apply the addon positions")
end


-- Party frames (2026-11-07): raid-style 72x72 squares in class colors, stacked to the left of the player portrait,
-- Blizzard's "Sort by Role" (tank > healer > dps; you sit alphabetically among the dps).
-- Written straight into the saved Edit Mode layout (C_EditMode.SaveLayouts) and applied on /reload. Opening or
-- closing Edit Mode from addon code, or giving the party frames a custom sort, taints the secure party frames on
-- Forever ("secret number value ... tainted by ForeverTweaks"), so neither is done here.
SLASH_QFPARTY1 = "/ftparty"
SLASH_QFPARTY2 = "/qfparty"
SlashCmdList.QFPARTY = function()
  if InCombatLockdown() then print("ForeverTweaks: leave combat first") return end
  local ok, err = pcall(function()
    local S, UF, PARTY = Enum.EditModeUnitFrameSetting, Enum.EditModeSystem.UnitFrame, Enum.EditModeUnitFrameSystemIndices.Party
    local info = C_EditMode.GetLayouts()
    local presets = EditModePresetLayoutManager and #EditModePresetLayoutManager:GetCopyOfPresetLayouts() or 2
    local layout = info.layouts[info.activeLayout - presets]
    if not layout then error("active Edit Mode layout is a preset; copy it to a custom layout first") end
    local want = {
      [S.UseRaidStylePartyFrames] = 1, [S.UseHorizontalGroups] = 0, [S.ShowPartyFrameBackground] = 0,
      [S.FrameWidth] = 72, [S.FrameHeight] = 72, [S.SortPlayersBy] = 0, -- Enum.SortPlayersBy.Role
    }
    local k = PlayerFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local x, y = PlayerFrame:GetLeft() * k - 8, PlayerFrame:GetBottom() * k + 5 * 72 + 4
    for _, sys in ipairs(layout.systems) do
      if sys.system == UF and sys.systemIndex == PARTY then
        sys.isInDefaultPosition = false
        sys.anchorInfo = { point = "TOPRIGHT", relativeTo = "UIParent", relativePoint = "BOTTOMLEFT", offsetX = x, offsetY = y }
        for _, s in ipairs(sys.settings) do
          if want[s.setting] ~= nil then s.value = want[s.setting] want[s.setting] = nil end
        end
        for setting, value in pairs(want) do table.insert(sys.settings, { setting = setting, value = value }) end
      end
    end
    C_EditMode.SaveLayouts(info)
  end)
  SetCVar("raidFramesDisplayClassColor", "1")
  print("ForeverTweaks party: " .. (ok and "saved, /reload to apply" or ("FAILED: " .. tostring(err))))
end

-- Once per account: re-save the party layout with Sort by Role (the first version set it through Edit Mode).
local partyOnce = CreateFrame("Frame")
partyOnce:RegisterEvent("PLAYER_LOGIN")
partyOnce:SetScript("OnEvent", function()
  C_Timer.After(8, function()
    if ForeverTweaksDB.partyRoleSort or InCombatLockdown() then return end
    SlashCmdList.QFPARTY()
    ForeverTweaksDB.partyRoleSort = true
  end)
end)

-- Player frame numbers (2026-11-07): health and mana shown as numbers on the player (and target) frame. Once.
local statusText = CreateFrame("Frame")
statusText:RegisterEvent("PLAYER_LOGIN")
statusText:SetScript("OnEvent", function()
  if ForeverTweaksDB.statusText then return end
  SetCVar("statusText", "1")
  SetCVar("statusTextDisplay", "NUMERIC")
  ForeverTweaksDB.statusText = true
end)

-- Witchcraft (2026-11-07): the daemon is started by Playnite when WoW launches (repo\Start-WitchcraftForWoW.ps1).
-- First login ever: show the calibration strip for 40 s while the launcher captures it, then reload.
-- Every login after that: run /witch bindprobe once out of combat.
local witch = CreateFrame("Frame")
witch:RegisterEvent("PLAYER_LOGIN")
witch:SetScript("OnEvent", function()
  local ace = LibStub and LibStub("AceAddon-3.0", true)
  local W = ace and ace:GetAddon("Witchcraft", true)
  if not (W and W.HandleSlash) then return end
  if not ForeverTweaksDB.witchCalibrated then
    C_Timer.After(5, function()
      W:HandleSlash("calibrate")
      print("ForeverTweaks: calibrating Witchcraft, keep WoW in front and the top-left strip uncovered")
      C_Timer.After(40, function()
        W:HandleSlash("calibrate off")
        ForeverTweaksDB.witchCalibrated = true
        -- ReloadUI needs a click or key press; calling it from a timer is blocked
        StaticPopupDialogs.FT_WITCH_RELOAD = { text = "Witchcraft is calibrated. Reload the UI to connect it?",
          button1 = RELOADUI or "Reload", button2 = CANCEL, OnAccept = function() ReloadUI() end,
          timeout = 0, whileDead = true, hideOnEscape = true }
        StaticPopup_Show("FT_WITCH_RELOAD")
      end)
    end)
    return
  end
  local function probe()
    if InCombatLockdown() then C_Timer.After(5, probe) return end
    W:HandleSlash("bindprobe")
  end
  C_Timer.After(6, probe)
end)

-- Platynator (2026-11-07): NPC name text 25% smaller in every design, once. Runs at Platynator's ADDON_LOADED,
-- after its saved variables exist but before Platynator builds its nameplates (this handler was registered first).
local platyName = CreateFrame("Frame")
platyName:RegisterEvent("ADDON_LOADED")
platyName:SetScript("OnEvent", function(self, _, name)
  if name ~= "Platynator" then return end
  self:UnregisterEvent("ADDON_LOADED")
  if type(ForeverTweaksDB) ~= "table" or ForeverTweaksDB.platyNameSmall or type(PLATYNATOR_CONFIG) ~= "table" then return end
  local function walk(t)
    for _, v in pairs(t) do
      if type(v) == "table" then
        if v.kind == "creatureName" then v.scale = (v.scale or 1) * 0.75 else walk(v) end
      end
    end
  end
  walk(PLATYNATOR_CONFIG)
  ForeverTweaksDB.platyNameSmall = true
end)

-- Platynator (2026-11-06): import the Jamestone profile (wago.io/xFmq0meO5, built for WoW Forever) once per character.
local platyImport = CreateFrame("Frame")
platyImport:RegisterEvent("PLAYER_LOGIN")
platyImport:SetScript("OnEvent", function()
  C_Timer.After(3, function()
    if not (Platynator and Platynator.API and Platynator.API.ImportString) then return end
    local me = UnitName("player") .. "-" .. GetRealmName()
    ForeverTweaksDB.platyImport = ForeverTweaksDB.platyImport or {}
    if ForeverTweaksDB.platyImport[me] then return end
    local ok, err = pcall(Platynator.API.ImportString, [[PLATY!1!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]], "Jamestone")
    if ok then ForeverTweaksDB.platyImport[me] = true else print("ForeverTweaks: Platynator import failed: " .. tostring(err)) end
  end)
end)

-- Talents Forever (2026-11-11): load Ruzangrad's Ret build into the planner. Popular #1 (12/8/31) with Vindication kept
-- instead of Unyielding Faith for leveling, Precision at 41-48. Runs again whenever TF_BUILD changes.
local TF_BUILD = "paladin/60/050050002-503-05233101201301351-jkmpql2stlwvnxyRTBEI-12"
local tfBuild = CreateFrame("Frame")
tfBuild:RegisterEvent("PLAYER_LOGIN")
tfBuild:SetScript("OnEvent", function()
  if UnitName("player") ~= "Ruzangrad" then return end
  C_Timer.After(3, function()
    local api = TalentsForeverBook and TalentsForeverBook.API
    if not (api and api.ImportCode and api.GetPlanCode) then return end
    local me = UnitName("player") .. "-" .. GetRealmName()
    ForeverTweaksDB.tfBuild = ForeverTweaksDB.tfBuild or {}
    if ForeverTweaksDB.tfBuild[me] == TF_BUILD then return end
    local ok, err = api.ImportCode(TF_BUILD)
    if ok then
      ForeverTweaksDB.tfBuild[me] = TF_BUILD
      print("ForeverTweaks: Talents Forever build loaded: " .. tostring(api.GetPlanCode()))
    else
      print("ForeverTweaks: Talents Forever import failed: " .. tostring(err))
    end
  end)
end)

-- Details! (2026-11-06): WoW Forever theme, applied once per character. Classic Blizzard window skin ("WoW Interface"),
-- Friz Quadrata text, class-colored bars, Forever teal (#99e6f2, same as Forever Quest Tint) on the title and status bar.
-- Window sits bottom right above the bags. Skips Details' first-run welcome window.
local detailsTheme = CreateFrame("Frame")
detailsTheme:RegisterEvent("PLAYER_LOGIN")
detailsTheme:SetScript("OnEvent", function()
  C_Timer.After(7, function()
    if not (Details and Details.GetInstance) then return end
    local me = UnitName("player") .. "-" .. GetRealmName()
    ForeverTweaksDB.detailsTheme = ForeverTweaksDB.detailsTheme or {}
    if ForeverTweaksDB.detailsTheme[me] then return end
    if InCombatLockdown() then print("ForeverTweaks: in combat, /reload later to theme Details") return end
    local ok, err = pcall(function()
      if DetailsWelcomeWindow then DetailsWelcomeWindow:Hide() end
      local inst = Details:GetInstance(1)
      if not inst then return end
      if not inst:IsEnabled() then inst:EnableInstance() end
      inst:ChangeSkin("WoW Interface")
      inst:SetBarSettings(16, "Blizzard", true)
      inst:SetBarTextSettings(11, "Friz Quadrata TT", nil, false, false, true, true)
      inst:AttributeMenu(nil, nil, nil, "Friz Quadrata TT", 11, { 0.6, 0.9, 0.95, 1 })
      inst:StatusBarColor(0.6, 0.9, 0.95, 1)
      inst:SetSize(250, 140)
      inst.baseframe:ClearAllPoints()
      inst.baseframe:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -60, 90)
      inst:SaveMainWindowPosition()
    end)
    if ok then ForeverTweaksDB.detailsTheme[me] = true else print("ForeverTweaks: Details theme failed: " .. tostring(err)) end
  end)
end)

-- Follow The Arrow (2026-11-13): a flat, smaller guide arrow in place of FTA's bulky 3D sprite. FTA still
-- picks the heading (its sprite cell) and the color; this swaps the texture, rotates it to that heading and
-- shrinks it. FTA's own arrival (down) arrow and status images are left alone.
local ftaArrow = CreateFrame("Frame")
ftaArrow:RegisterEvent("PLAYER_LOGIN")
ftaArrow:SetScript("OnEvent", function()
  C_Timer.After(2, function()
    local f = FTA_GuideArrow
    local holder = f and f:GetChildren()
    local tex = holder and holder:GetRegions()
    if not (tex and tex.SetRotation) then return end
    local CLEAN, SIZE, CELLS = "Interface\\AddOns\\ForeverTweaks\\Media\\ArrowClean.tga", 44, 108
    local FTA_UP = "Interface\\AddOns\\FollowTheArrow\\Images\\ArrowV2Test.tga"
    f:HookScript("OnUpdate", function()
      local cell = tex._ftaSpriteCell
      local arrived = false
      for _, r in ipairs({ f:GetRegions() }) do
        if r.GetText and r:GetText() == "Arrived" then arrived = true break end
      end
      if arrived or not cell or not tex:IsShown() then
        if tex._ftClean then  -- hand FTA back its own sprite as it left it
          tex._ftClean = nil; tex:SetRotation(0); tex:SetSize(80, 80); tex:SetTexture(FTA_UP); tex._ftaSpriteCell = nil
          tex:ClearAllPoints(); tex:SetPoint("CENTER", holder, "CENTER", 0, 0)
        end
        return
      end
      if not tex._ftClean then
        if not tex:SetTexture(CLEAN) then return end
        tex._ftClean = true
        -- sit at the bottom of FTA's 80px frame, right above its distance text
        tex:ClearAllPoints(); tex:SetPoint("BOTTOM", holder, "BOTTOM", 0, 2)
      end
      tex:SetTexCoord(0, 1, 0, 1)
      tex:SetSize(SIZE, SIZE)
      tex:SetRotation(cell / CELLS * 2 * math.pi)
    end)
  end)
end)

-- TUI Compass (2026-11-16): the compass ignores the map waypoint, so mirror it (map pin, Follow The Arrow,
-- Shortest Path) into the compass's one custom marker. Clearing the waypoint only clears a marker made here.
local compassPin = CreateFrame("Frame")
compassPin:RegisterEvent("PLAYER_ENTERING_WORLD")
compassPin:RegisterEvent("USER_WAYPOINT_UPDATED")
compassPin:SetScript("OnEvent", function()
  local C = WarcraftCompass
  if not (C and C.Custom and C.db) then return end
  local cur, wp = C.db.custom, C_Map.GetUserWaypoint()
  if not wp then
    if cur and cur.ftPin then C.Custom.Clear() end
    return
  end
  local x, y = wp.position:GetXY()
  x, y = x * 100, y * 100
  if cur and cur.map == wp.uiMapID and math.abs(cur.x - x) < .05 and math.abs(cur.y - y) < .05 then return end
  if C.Custom.Set(wp.uiMapID, x, y) and C.db.custom then C.db.custom.ftPin = true end
end)
