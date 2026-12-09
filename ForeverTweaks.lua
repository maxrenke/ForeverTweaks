-- ForeverTweaks (formerly QuestFilter): personal tweaks for WoW Forever. See README.md.
-- /ft lists the commands.
SLASH_FOREVERTWEAKS1 = "/ft"
-- ForeverThreat (loads before this) also claims /ft; give it /fthreat instead
if SLASH_FOREVERTHREAT2 == "/ft" then SLASH_FOREVERTHREAT2 = "/fthreat" end
SlashCmdList.FOREVERTWEAKS = function()
  for _, line in ipairs({
    "/ftquests - quest automation on or off",
    "/ftlayout (/qflayout) - re-apply the HUD layout",
    "/ftui - Standard, GW2 immersive or GW2 competitive UI (standard, immersive, competitive)",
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
-- Perf log (2026-11-23): at logout every loaded addon's profiler numbers for the session go to
-- ForeverTweaksDB.perfLog (last 5 sessions), so a performance audit can read real numbers with the game closed.
do
  -- The profiler returns nothing by PLAYER_LOGOUT (every saved row was empty), so it is read every 60 s and the
  -- last good reading is what logout saves.
  local function read()
    local P, M = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric
    if not (P and P.GetAddOnMetric and M) or (P.IsEnabled and not P.IsEnabled()) then return end
    local keys = { "SessionAverageTime", "RecentAverageTime", "PeakTime", "CountTimeOver1Ms", "CountTimeOver5Ms",
      "CountTimeOver10Ms", "CountTimeOver50Ms", "CountTimeOver100Ms", "CountTimeOver500Ms" }
    local rows = {}
    for i = 1, C_AddOns.GetNumAddOns() do
      local name = C_AddOns.GetAddOnInfo(i)
      if C_AddOns.IsAddOnLoaded(i) then
        local r = {}
        for _, k in ipairs(keys) do
          local ok, v = M[k] and pcall(P.GetAddOnMetric, name, M[k])
          if ok and type(v) == "number" and not (issecretvalue and issecretvalue(v)) then r[k] = v end
        end
        if next(r) then rows[name] = r end
      end
    end
    if next(rows) then return rows end
  end
  local last
  C_Timer.NewTicker(60, function() last = read() or last end)
  local lf = CreateFrame("Frame")
  lf:RegisterEvent("PLAYER_LOGOUT")
  lf:SetScript("OnEvent", function()
    local rows = read() or last
    if not rows then return end
    local log = ForeverTweaksDB.perfLog or {}
    table.insert(log, 1, { at = date("%Y-%m-%d %H:%M"), char = UnitName("player"), seconds = math.floor(GetTime() - (ForeverTweaksPerfStart or GetTime())), addons = rows })
    while #log > 5 do table.remove(log) end
    ForeverTweaksDB.perfLog = log
  end)
  ForeverTweaksPerfStart = GetTime()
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

-- /ftquests: quest automation on or off.
SLASH_QUESTFILTER1 = "/ftquests"
SlashCmdList.QUESTFILTER = function()
  ForeverTweaksDB.enabled = not ForeverTweaksDB.enabled
  print("ForeverTweaks quest automation " .. (ForeverTweaksDB.enabled and "on" or "off"))
end

-- Judge Cycle (2026-11-20): account macro with the Judgement icon, created if missing.
local judge = CreateFrame("Frame")
judge:RegisterEvent("PLAYER_LOGIN")
judge:SetScript("OnEvent", function()
  C_Timer.After(3, function()
    if InCombatLockdown() or GetMacroIndexByName("Judge Cycle") ~= 0 then return end
    local ok, err = pcall(CreateMacro, "Judge Cycle", 135959,
      "/castsequence reset=target Seal of the Crusader, Judgement, Seal of Righteousness, Judgement", false)
    if not ok then print("ForeverTweaks: could not create Judge Cycle: " .. tostring(err)) end
  end)
end)

-- CraftBuddy (2026-11-28): account macro that opens CraftBuddy, with the Blacksmithing icon, created if missing (like
-- the jewel games' macros). WoW is running when it is added, so macros-cache.txt cannot be edited by hand.
local cbMacro = CreateFrame("Frame")
cbMacro:RegisterEvent("PLAYER_LOGIN")
cbMacro:SetScript("OnEvent", function()
  C_Timer.After(3, function()
    if InCombatLockdown() or not _G.CraftBuddy or GetMacroIndexByName("CraftBuddy") ~= 0 then return end
    local ok, err = pcall(CreateMacro, "CraftBuddy", "Trade_BlackSmithing", "/craftbuddy", false)
    if not ok then print("ForeverTweaks: could not create the CraftBuddy macro: " .. tostring(err)) end
  end)
end)

-- Weightstone (2026-11-20): account macro that puts the weightstone from the bags on the main-hand weapon (and accepts
-- the replace-enchant popup), with the weightstone icon, created if missing.
local stone = CreateFrame("Frame")
stone:RegisterEvent("PLAYER_LOGIN")
stone:SetScript("OnEvent", function()
  C_Timer.After(3.5, function()
    if InCombatLockdown() or GetMacroIndexByName("Weightstone") ~= 0 then return end
    local icon = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(3239) or "INV_Stone_WeightStone_01"
    local ok, err = pcall(CreateMacro, "Weightstone", icon,
      "#showtooltip Rough Weightstone\n/use Rough Weightstone\n/use 16\n/click StaticPopup1Button1", false)
    if not ok then print("ForeverTweaks: could not create Weightstone: " .. tostring(err)) end
  end)
end)
-- The Weightstone macro uses the worst stone in the bags first (Rough, then Coarse, Heavy, Solid, Dense) so old
-- stones get used up (a macro can't check counts, so it is rewritten out of combat whenever the bags change).
local STONES = { { 3239, "Rough Weightstone" }, { 3240, "Coarse Weightstone" }, { 3241, "Heavy Weightstone" },
  { 7965, "Solid Weightstone" }, { 12643, "Dense Weightstone" } }
local function pickStone()
  if InCombatLockdown() then return end
  local idx = GetMacroIndexByName("Weightstone")
  if idx == 0 then return end
  local id, name = 3239, "Rough Weightstone"
  for _, s in ipairs(STONES) do
    if (C_Item.GetItemCount(s[1]) or 0) > 0 then id, name = s[1], s[2] break end
  end
  local body = "#showtooltip " .. name .. "\n/use " .. name .. "\n/use 16\n/click StaticPopup1Button1"
  if GetMacroBody(idx) ~= body then
    pcall(EditMacro, idx, nil, C_Item.GetItemIconByID(id) or "INV_Stone_WeightStone_01", body)
  end
end
local stonePick = CreateFrame("Frame")
stonePick:RegisterEvent("PLAYER_LOGIN")
stonePick:RegisterEvent("BAG_UPDATE_DELAYED")
stonePick:RegisterEvent("PLAYER_REGEN_ENABLED")
stonePick:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then C_Timer.After(4, pickStone) else pickStone() end
end)

-- Addons with custom minimap buttons that Leatrix Plus cannot hide. Re-register them as standard LibDBIcon
-- buttons (Leatrix shows those on hover) and hide the originals. No icon given: the original's icon is used.
local WRAP = {
  { "PlateSCTMinimapButton", "PlateSCT" },
  { "WidsithRecordingIcon", "Widsith", "Interface\\AddOns\\Widsith\\media\\flame" },
  { "OneKeyFishingMinimapButton", "One Key Fishing", "Interface\\Icons\\Trade_Fishing" },
  { "MailworthyMinimapButton", "Mailworthy", "Interface\\AddOns\\Mailworthy\\Textures\\Icon" },
  { "MekkaBoyMinimapButton", "MekkaBoy", "Interface\\AddOns\\MekkaBoy\\Art\\icon.tga" },
  { "CDTL3MinimapButton", "CDTL3", "Interface\\AddOns\\CooldownTimeline3\\Media\\minimap.tga" },
  { "WindupMinimapButton", "Windup", "Interface\\AddOns\\Windup\\Media\\logo" },
  { "PassLootForeverMinimapButton", "PassLoot Forever", "Interface\\Icons\\INV_Misc_Coin_02" },
  { "ForeverSmartGraphicsMinimapButton", "Smart Graphics", "Interface\\AddOns\\ForeverSmartGraphics\\Media\\logo" },
}
-- Bejeweled and Bejewelcraft (2026-11-20): no minimap button at all; open them with /bej and /bjc.
local function hideGameButtons()
  if type(BejeweledProfile) == "table" and type(BejeweledProfile.settings) == "table" then BejeweledProfile.settings.hideMinimap = true end
  if type(BejewelcraftDB) == "table" then BejewelcraftDB.minimap = false end
  for _, name in ipairs({ "BejeweledMinimapIcon", "BejewelcraftMinimapButton" }) do
    local b = _G[name]
    if b and not b.ftHidden then b.ftHidden = true b:Hide() b:HookScript("OnShow", b.Hide) end
  end
end
local wrap = CreateFrame("Frame")
wrap:RegisterEvent("PLAYER_LOGIN")
wrap:SetScript("OnEvent", function()
  C_Timer.After(5, function()
    hideGameButtons()
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    local icon = LibStub and LibStub("LibDBIcon-1.0", true)
    if not ldb or not icon then return end
    ForeverTweaksDB.icons = ForeverTweaksDB.icons or {}
    for _, w in ipairs(WRAP) do
      local orig = type(w[1]) == "function" and w[1]() or _G[w[1]]
      if orig and not icon:IsRegistered("QF_" .. w[2]) then
        local tex = w[3] or (orig.icon and orig.icon.GetTexture and orig.icon:GetTexture()) or "Interface\\Icons\\INV_Misc_QuestionMark"
        local obj = ldb:NewDataObject("QF_" .. w[2], {
          type = "launcher", label = w[2], icon = tex, iconCoords = w[4],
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

-- CDTL3 (Cooldown Timeline 3) for Ruzangrad: its own profile "Ruzangrad - Paladin" (other characters keep Default),
-- switched back to every login: Forever's character key changes between sessions, so CDTL3 can start Ruzangrad on Default.
local CDTL_PROFILE = "Ruzangrad - Paladin"
local cdtl = CreateFrame("Frame")
cdtl:RegisterEvent("PLAYER_LOGIN")
cdtl:SetScript("OnEvent", function()
  C_Timer.After(2, function()
    local C = _G.CDTL3
    if not (C and C.db) or not (UnitName("player") or ""):match("^Ruzangrad") then return end
    if C.db:GetCurrentProfile() ~= CDTL_PROFILE then pcall(C.db.SetProfile, C.db, CDTL_PROFILE) end
  end)
end)

-- ForeverRecipes keeps its tooltip switches account-wide. Ruzangrad (no Enchanting; Bankstander disenchants) has the
-- "DE value" and "Disenchant possibilities" lines off; the next other character to log in gets them back.
local frDE = CreateFrame("Frame")
frDE:RegisterEvent("PLAYER_LOGIN")
frDE:SetScript("OnEvent", function()
  local db = _G.ForeverRecipesDB
  if type(db) ~= "table" then return end
  local off = (UnitName("player") or ""):match("^Ruzangrad") ~= nil
  if off then
    db.showTooltipDEValue, db.showTooltipDEPossibilities = false, false
  elseif ForeverTweaksDB.frDEOff then
    db.showTooltipDEValue, db.showTooltipDEPossibilities = nil, nil
  end
  ForeverTweaksDB.frDEOff = off or nil
end)

-- A large icon for a debuff on you that you can dispel (the game's RAID filter: Purify's poison and disease, and more
-- as you learn Cleanse), above and right of the target frame. Addons may not read your auras in combat, so it is the
-- game's own aura container (as DandersFrames and Arc Auras use): the game picks the aura and fills the icon, the
-- swipe and the stack count; this only builds the parts.
do
  local DISPEL_X, DISPEL_Y, DISPEL_SIZE = 230, 720, 64  -- from the bottom centre of the screen, in UI units
  if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then C_AddOns.LoadAddOn("Blizzard_AuraContainer") end
  local ok, c = pcall(CreateFrame, "AuraContainer", "ForeverTweaksDispelIcon", UIParent, "CustomAuraContainerTemplate")
  if ok and c and c.AddAuraGroup then
    c:SetSize(DISPEL_SIZE, DISPEL_SIZE)
    c:SetPoint("CENTER", UIParent, "BOTTOM", DISPEL_X, DISPEL_Y)
    c:SetUnit("player")
    c:EnableMouse(false)
    c:AddAuraGroup("dispel", "HARMFUL|RAID", {
      maxFrameCount = 1,
      initializeFrame = function(b)
        b:SetSize(DISPEL_SIZE, DISPEL_SIZE)
        if b._ftBuilt then return end
        b._ftBuilt = true
        if b.SetMouseClickEnabled then b:SetMouseClickEnabled(false) end
        local border = b:CreateTexture(nil, "BACKGROUND")
        border:SetPoint("TOPLEFT", -3, 3)
        border:SetPoint("BOTTOMRIGHT", 3, -3)
        border:SetColorTexture(0.48, 0.78, 0, 1)
        local icon = b:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints()
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
        cd:SetAllPoints()
        cd:SetReverse(true)
        local count = cd:CreateFontString(nil, "OVERLAY", "NumberFontNormalLarge")
        count:SetPoint("BOTTOMRIGHT", -2, 2)
        b:SetIcon(icon)
        b:SetDurationCooldown(cd)
        if b.SetApplicationCount then b:SetApplicationCount(count, {}) end
      end,
      layout = { elementSpacing = 0, lineSpacing = 0, groupSpacing = 0, groupLineSpacing = 0 },
    })
    c:SetEnabled(true)
  end
end

-- WaypointUI's floating marker draws only while the game super-tracks something. When a map waypoint exists
-- (Follow The Arrow sets one) and nothing is super-tracked, it is tracked again, checked every 2 s.
C_Timer.NewTicker(2, function()
  local ST = C_SuperTrack
  if ST and C_Map.HasUserWaypoint and C_Map.HasUserWaypoint() and not ST.IsSuperTrackingAnything() then
    pcall(ST.SetSuperTrackedUserWaypoint, true)
  end
end)

-- The game's Cooldown Manager stays off (Arc Auras shows the cooldowns), set every login since the game can turn it
-- back on.
local looks = CreateFrame("Frame")
looks:RegisterEvent("PLAYER_LOGIN")
looks:SetScript("OnEvent", function()
  -- Left alone while EllesmereUI's Cooldown Manager is loaded: it is built on the game's one.
  if not C_AddOns.IsAddOnLoaded("EllesmereUICooldownManager") then pcall(SetCVar, "cooldownViewerEnabled", "0") end
  pcall(SetCVar, "showSwingTimer", "0")  -- the game's own swing bar; Arc Auras has one
end)

-- EllesmereUI Cooldown Manager for Ruzangrad, laid out like the Arc Auras paladin profile (2026-12-01): Rotation on
-- the Cooldowns bar; Utility, Defences and Items (trinkets, one healing and one mana potion) on the Utility bar.
-- Arc Auras matches spells by name, so the IDs are looked up here (the known rank). Each spell is added once, the
-- first login it is known, so later-learned spells join as they did in Arc; one removed in EllesmereUI stays removed.
-- The first run replaces EllesmereUI's default picks and asks for a reload.
local EUI_CDM = {
  cooldowns = { "Holy Strike", "Judgement", "Consecration", "Seal of Righteousness", "Hammer of Wrath", "Holy Shield",
    "Holy Shock", "Light's Vigil" },
  utility = { "Divine Favor", "Templar's Bulwark", "Repentance", "Swift Judgement", "Voice of Truth", "Hammer of Justice",
    "Exorcism", "Holy Wrath", "Divine Shield", "Divine Protection", "Lay on Hands", "Turn Undead", "Perception",
    "Blessing of Freedom", "Blessing of Protection", "Blessing of Sacrifice", "Light's Fury", "Divine Intervention" },
}
StaticPopupDialogs.FT_EUI_CDM_RELOAD = { text = "ForeverTweaks set up EllesmereUI's Cooldown Manager from your Arc Auras layout. Reload the UI to show it?",
  button1 = RELOADUI or "Reload", button2 = CANCEL, OnAccept = function() ReloadUI() end,
  timeout = 0, whileDead = true, hideOnEscape = true }
local euiCdm = CreateFrame("Frame")
euiCdm:RegisterEvent("PLAYER_LOGIN")
euiCdm:SetScript("OnEvent", function()
  if not C_AddOns.IsAddOnLoaded("EllesmereUICooldownManager") or not (UnitName("player") or ""):match("^Ruzangrad") then return end
  C_Timer.After(3, function()
    local sa = EllesmereUIDB and EllesmereUIDB.spellAssignments
    local prof = sa and sa.profiles and sa.profiles[EllesmereUIDB.activeProfile or "Default"]
    if not (prof and type(prof.specProfiles) == "table" and next(prof.specProfiles)) then return end
    local st = ForeverTweaksDB.euiCdm or { added = {} }
    ForeverTweaksDB.euiCdm = st
    local first = not st.done
    local adds = { cooldowns = {}, utility = {} }
    for bar, names in pairs(EUI_CDM) do
      for _, name in ipairs(names) do
        local info = not st.added[name] and C_Spell.GetSpellInfo(name)
        if info and info.spellID then tinsert(adds[bar], info.spellID) st.added[name] = true end
      end
    end
    for _, slot in ipairs({ 13, 14 }) do  -- trinket slots (EllesmereUI's -13 / -14 markers)
      if not st.added["slot" .. slot] then tinsert(adds.utility, -slot) st.added["slot" .. slot] = true end
    end
    for _, kind in ipairs({ "Healing Potion", "Mana Potion" }) do  -- the first one in the bags (they share a cooldown)
      if not st.added[kind] then
        for bag = 0, 4 do
          for s = 1, C_Container.GetContainerNumSlots(bag) do
            local id = C_Container.GetContainerItemID(bag, s)
            local n = id and C_Item.GetItemNameByID(id)
            if n and n:find(kind .. "$") and not st.added[kind] then tinsert(adds.utility, -id) st.added[kind] = true end
          end
        end
      end
    end
    local any = #adds.cooldowns + #adds.utility > 0
    for _, spec in pairs(prof.specProfiles) do
      spec.barSpells = spec.barSpells or {}
      for bar, list in pairs(adds) do
        local bs = spec.barSpells[bar] or {}
        spec.barSpells[bar] = bs
        if first then bs.assignedSpells = {} end
        bs.assignedSpells = bs.assignedSpells or {}
        for _, id in ipairs(list) do
          local have
          for _, x in ipairs(bs.assignedSpells) do if x == id then have = true end end
          if not have then tinsert(bs.assignedSpells, id) end
        end
      end
    end
    st.done = true
    if first then StaticPopup_Show("FT_EUI_CDM_RELOAD")
    elseif any then print("|cff99e6f2ForeverTweaks|r added newly learned spells to EllesmereUI's Cooldown Manager; /reload to show them.") end
  end)
end)

-- PassLoot Forever (2026-12-01): Ruzangrad's stat score uses the Retribution weights. The addon keys its spec choice
-- by character GUID (first paladin preset, Holy, when unset), so it is set again every login.
local plf = CreateFrame("Frame")
plf:RegisterEvent("PLAYER_LOGIN")
plf:SetScript("OnEvent", function()
  local db = _G.PassLootForeverDB
  local guid = UnitGUID("player")
  if type(db) ~= "table" or not guid or not (UnitName("player") or ""):match("^Ruzangrad") then return end
  db.statPreset = type(db.statPreset) == "table" and db.statPreset or {}
  db.statPreset[guid] = "PALADIN_RET"
end)

-- Dungeon complete fanfare (2026-12-06), like Retail's: the final boss of a dungeon dies (encounter end, named as
-- Forever Dungeon Journal's final boss of the dungeon you are in), or Dungeon Journal's run log marks the run complete
-- (every boss down). Once per minute at most. /ftfanfare plays it. The sound is DBM's victory fanfare (DBM-Core's
-- default EventSoundVictory2), the one heard on Retail boss kills; it needs DBM-Core installed.
local function playFanfare()
  PlaySoundFile("Interface\\AddOns\\DBM-Core\\sounds\\Victory\\SmoothMcGroove_Fanfare.ogg", "Master")
end
SLASH_FTFANFARE1 = "/ftfanfare"
SlashCmdList.FTFANFARE = playFanfare
local lastFanfare = 0
local function fanfare()
  if GetTime() - lastFanfare < 60 then return end
  lastFanfare = GetTime()
  playFanfare()
end
local fan = CreateFrame("Frame")
fan:RegisterEvent("PLAYER_LOGIN")
fan:RegisterEvent("ENCOUNTER_END")
fan:RegisterEvent("BOSS_KILL")
fan:SetScript("OnEvent", function(_, event, ...)
  local FDJ = _G.ForeverDungeonJournal_NS
  if event == "PLAYER_LOGIN" then
    if FDJ and type(FDJ.RunLogSummary) == "function" then
      hooksecurefunc(FDJ, "RunLogSummary", function(run) if type(run) == "table" and run.completed and not run.test then fanfare() end end)
    end
    return
  end
  local name, success
  if event == "ENCOUNTER_END" then local _; _, name, _, _, success = ... else local _; _, name = ...; success = 1 end
  if success ~= 1 or type(name) ~= "string" or (issecretvalue and issecretvalue(name)) then return end
  if not (FDJ and FDJ.CurrentDungeon and FDJ.FinalBossOf) then return end
  local ok, dungeon = pcall(FDJ.CurrentDungeon)
  if not ok or not dungeon then return end
  local ok2, _, finals = pcall(FDJ.FinalBossOf, dungeon)
  if ok2 and type(finals) == "table" and finals[name:lower()] then fanfare() end
end)

-- Character window side tabs (2026-12-02): Gear Herald and Talents Forever both add a seventh tab under the last
-- native one, at the same spot, so Talents Forever's covered Gear Herald's. Talents Forever's moves one place down.
local function stackCharTabs()
  local tf = _G.TalentsForeverBookCharacterTab
  if not tf or not C_AddOns.IsAddOnLoaded("GearHerald") then return end
  local last
  for i = 1, 6 do
    local t = _G["CharacterFrameModeTab" .. i]
    if t and t:IsShown() then last = t end
  end
  if not last then return end
  tf:ClearAllPoints()
  tf:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, -(last:GetHeight() + 4))
end
local charTabs = CreateFrame("Frame")
charTabs:RegisterEvent("PLAYER_LOGIN")
charTabs:SetScript("OnEvent", function()
  if not CharacterFrame then return end
  CharacterFrame:HookScript("OnShow", function() C_Timer.After(0, stackCharTabs) end)
  if CharacterFrame.UpdateTabLayout then hooksecurefunc(CharacterFrame, "UpdateTabLayout", function() C_Timer.After(0, stackCharTabs) end) end
end)

-- Minimap coordinates and FPS (2026-11-20, replacing EnhanceQoL's minimap stats): the game's own player coordinates
-- under the minimap (Leatrix Plus positions them), and an FPS line under those, updated once a second.
local mmStats = CreateFrame("Frame")
mmStats:RegisterEvent("PLAYER_LOGIN")
mmStats:SetScript("OnEvent", function()
  if C_AddOns.IsAddOnLoaded("EllesmereUIMinimap") then return end  -- it has its own coordinates and FPS
  pcall(SetCVar, "minimapShowPlayerCoords", "1")
  local coords = MinimapCluster and MinimapCluster.MinimapContainer and MinimapCluster.MinimapContainer.PlayerCoords
  local fps = Minimap:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  fps:SetTextColor(1, 1, 1)
  if coords then fps:SetPoint("TOP", coords, "BOTTOM", 0, -2) else fps:SetPoint("TOP", Minimap, "BOTTOM", 0, -20) end
  C_Timer.NewTicker(1, function() fps:SetFormattedText("%d fps", GetFramerate() + 0.5) end)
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

-- /qflayout (2026-11-05): HUD layout by code. Centred stack from the bottom: XP bar, Action Bar 1, 2, 3.
-- Bar art off. Swing timer right above the stack, stance bar left of bar 3. Positions are in UIParent units (screen is about 2133 x 1200). /reload afterwards.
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
  -- Stance (aura) bar as one vertical column left of bars 2 and 3
  step("stance bar", function()
    local f = M:GetRegisteredSystemFrame(AB, IDX.StanceBar)
    M:OnSystemSettingChange(f, S.Orientation, 1)
    M:OnSystemSettingChange(f, S.NumRows, 1)
    place(f, "BOTTOM", -287, 19 + BAR_H + GAP)
  end)
  -- Player and target frames level with the middle of the Arc Auras stack, one each side of it
  local UF, UFI = Enum.EditModeSystem.UnitFrame, Enum.EditModeUnitFrameSystemIndices
  step("player frame", function() place(M:GetRegisteredSystemFrame(UF, UFI.Player), "BOTTOM", -340, 335) end)
  step("target frame", function() place(M:GetRegisteredSystemFrame(UF, UFI.Target), "BOTTOM", 340, 335) end)
  step("save", function() M:SaveLayoutChanges() end)
  step("close edit mode", function() HideUIPanel(M) end)

  print("ForeverTweaks layout: done")
end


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

-- No games on flights (2026-11-30), every login and every character: Bejeweled (per character: no auto-open, no new
-- game), JewelDoku (flight open mode off), MekkaBoy (no auto-open) and Polestar's "Play a game?" card (arcade off).
-- false, not nil, so Bejeweled's defaults don't fill them back in.
local noFlightGames = CreateFrame("Frame")
noFlightGames:RegisterEvent("PLAYER_LOGIN")
noFlightGames:SetScript("OnEvent", function()
  local bj = type(BejeweledProfile) == "table" and BejeweledProfile.settings
  if type(bj) == "table" then bj.openFlightStart, bj.newGameFlight = false, false end
  -- A continued game comes back with an empty board on Forever (new games are fine): no saved game, a fresh board
  if type(bj) == "table" then bj.classicInProgress, bj.savedState = nil, nil end
  local jd = type(JewelDokuDB) == "table" and JewelDokuDB.settings
  if type(jd) == "table" then jd.flightOpenMode = "off" end
  if type(MekkaBoyDB) == "table" and type(MekkaBoyDB.opt) == "table" then MekkaBoyDB.opt.auto = false end
  local P = _G.Polestar
  if P and P.Get and P.Set and P.Get("arcade.game") ~= "none" then P.Set("arcade.game", "none") end
end)

-- UI modes (2026-11-30): /ftui standard | immersive | competitive, per character (ForeverTweaksDB.ui). Standard is the
-- usual HUD with GW2 UI switched off. The other two are GW2 UI with Darens' "GW2 immersive" and "GW2 Competive"
-- profiles (GW2Profiles.lua), changed so this setup's own addons keep their jobs in every mode: Arc Auras and CDTL3
-- (centre stack), Danders (party), Bagnon (bags), Leatrix Plus (minimap), Questie and Polestar (quest tracker),
-- SmoothExperienceBar (XP bar), PlateSCT (combat text). The Edit Mode layout is the same in all three. The target frame
-- sits where Standard has it (BOTTOM +340, 335); in competitive the health globe takes the player frame's spot (-340).
local GW2_PROFILES = { immersive = "FT GW2 Immersive", competitive = "FT GW2 Competitive" }
local GW2_IMPORT = 1 -- raise to import both profiles again (drops what was moved in GW2 UI since)

StaticPopupDialogs.FOREVERTWEAKS_UI_RELOAD = {
  text = "ForeverTweaks: this character uses the Standard UI, so GW2 UI was switched off. Reload now?",
  button1 = RELOADUI or "Reload", button2 = CANCEL, OnAccept = function() ReloadUI() end,
  timeout = 0, whileDead = true, hideOnEscape = true,
}

local function gw2Patch(p, mode)
  local function pos(t, point, rel, x, y) t.pos = { hasMoved = true, point = point, relativePoint = rel, xOfs = x, yOfs = y } end
  p.groupFrames.enabled = false
  for _, k in ipairs({ "party", "raid10", "raid25", "raid40", "maintank", "partyPet", "raidPet" }) do
    if type(p.groupFrames[k]) == "table" then p.groupFrames[k].enabled = false end
  end
  p.unitframes.party.enabled = false
  p.bags.enabled, p.minimap.enabled, p.objectives.enabled, p.hud.xpBar = false, false, false, false
  table.insert(p.incompatibleAddons.FloatingCombatText.Addons, "PlateSCT")
  pos(p.unitframes.target, "BOTTOM", "BOTTOM", 340, 335)
  if mode == "competitive" then
    pos(p.unitframes.healthGlobe, "BOTTOM", "BOTTOM", -340, 335)
    pos(p.powerBar, "BOTTOMLEFT", "BOTTOM", -494, 348) -- the video's offset from the globe
    p.castingbar.pos.yOfs = 165 -- above the game's bar 3 (top at 158)
  end
end

local function gw2Import(GW)
  local function num(t)
    for k, v in next, t do
      if type(v) == "table" then num(v) elseif tonumber(v) then t[k] = tonumber(v) end
    end
  end
  for mode, name in pairs(GW2_PROFILES) do
    local _, _, data = GW.DecodeProfile(ForeverTweaksGW2[mode])
    if type(data) ~= "table" then error("could not read the " .. mode .. " profile") end
    num(data)
    if GW.MigrateProfileSettings then GW.MigrateProfileSettings(data) end
    gw2Patch(data, mode)
    GW.globalSettings.profiles[name] = data
    if GW.global and GW.global.layouts then GW.global.layouts[(GW.L and GW.L["Profiles"] or "Profiles") .. " - " .. name] = nil end
  end
end

-- At login, before GW2 UI builds its frames (it loads after ForeverTweaks, so its PLAYER_LOGIN comes second): the
-- profiles go in once, the mode's profile is made active, and GW2 UI is switched off on a Standard character.
local uiMode = CreateFrame("Frame")
uiMode:RegisterEvent("PLAYER_LOGIN")
uiMode:SetScript("OnEvent", function()
  local GW, me = _G.GW2_ADDON, UnitName("player")
  if not (GW and GW.globalSettings) then return end
  if GW.private and GW.private.GW2_UI_VERSION == "WELCOME" and GW.GetVersionString then
    GW.private.GW2_UI_VERSION = GW.GetVersionString() -- no setup guide: the profile below is the setup
  end
  local name = GW2_PROFILES[(ForeverTweaksDB.ui or {})[me]]
  if not name then
    C_AddOns.DisableAddOn("GW2_UI", me)
    StaticPopup_Show("FOREVERTWEAKS_UI_RELOAD")
    return
  end
  if (ForeverTweaksDB.gw2Import or 0) < GW2_IMPORT or not GW.globalSettings.profiles[name] then
    local ok, err = pcall(gw2Import, GW)
    if not ok then print("|cff99e6f2ForeverTweaks|r GW2 UI profiles not imported: " .. tostring(err)) return end
    ForeverTweaksDB.gw2Import = GW2_IMPORT
  end
  if GW.globalSettings:GetCurrentProfile() ~= name then GW.globalSettings:SetProfile(name) end
end)

SLASH_FTUI1 = "/ftui"
SlashCmdList.FTUI = function(msg)
  local mode, me = strlower(strtrim(msg or "")), UnitName("player")
  ForeverTweaksDB.ui = ForeverTweaksDB.ui or {}
  if mode ~= "standard" and not GW2_PROFILES[mode] then
    print("|cff99e6f2ForeverTweaks|r UI: " .. (ForeverTweaksDB.ui[me] or "standard") .. ". /ftui standard, immersive or competitive")
    return
  end
  if InCombatLockdown() then print("ForeverTweaks: leave combat first") return end
  local ok, _, _, _, _, why = pcall(C_AddOns.GetAddOnInfo, "GW2_UI")
  if mode ~= "standard" and (not ok or why == "MISSING") then print("|cff99e6f2ForeverTweaks|r GW2 UI is not installed") return end
  if mode == "standard" then
    ForeverTweaksDB.ui[me] = nil
    C_AddOns.DisableAddOn("GW2_UI", me)
  else
    ForeverTweaksDB.ui[me] = mode
    C_AddOns.EnableAddOn("GW2_UI", me)
    local GW = _G.GW2_ADDON
    if GW and GW.globalSettings and GW.globalSettings.profiles[GW2_PROFILES[mode]] then GW.globalSettings:SetProfile(GW2_PROFILES[mode]) end
  end
  ReloadUI()
end
