-- ForeverTweaks (formerly QuestFilter): personal tweaks for WoW Forever. See README.md.
-- /ft lists the commands.
SLASH_FOREVERTWEAKS1 = "/ft"
-- ForeverThreat (loads before this) also claims /ft; give it /fthreat instead
if SLASH_FOREVERTHREAT2 == "/ft" then SLASH_FOREVERTHREAT2 = "/fthreat" end
SlashCmdList.FOREVERTWEAKS = function()
  for _, line in ipairs({
    "/ftquests - quest automation on or off",
    "/ftlayout (/qflayout) - re-apply the HUD layout",
    "/ftparty (/qfparty) - re-apply the party frame layout",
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

-- /ftquests: quest automation on or off.
SLASH_QUESTFILTER1 = "/ftquests"
SlashCmdList.QUESTFILTER = function()
  ForeverTweaksDB.enabled = not ForeverTweaksDB.enabled
  print("ForeverTweaks quest automation " .. (ForeverTweaksDB.enabled and "on" or "off"))
end

-- Judge Cycle (2026-11-20): account macro with the Judgement icon, created if missing and put once per Paladin on
-- the main-bar button bound to G when that button is empty.
local judge = CreateFrame("Frame")
judge:RegisterEvent("PLAYER_LOGIN")
judge:SetScript("OnEvent", function()
  C_Timer.After(3, function()
    if InCombatLockdown() then return end
    if GetMacroIndexByName("Judge Cycle") == 0 then
      local ok, err = pcall(CreateMacro, "Judge Cycle", 135959,
        "/castsequence reset=target Seal of the Crusader, Judgement, Seal of Righteousness, Judgement", false)
      if not ok then print("ForeverTweaks: could not create Judge Cycle: " .. tostring(err)) return end
    end
    local me = UnitName("player") .. "-" .. GetRealmName()
    ForeverTweaksDB.judgeCycleG = ForeverTweaksDB.judgeCycleG or {}
    local slot = tonumber((GetBindingAction("G") or ""):match("^ACTIONBUTTON(%d+)$"))
    if ForeverTweaksDB.judgeCycleG[me] or not slot or select(2, UnitClass("player")) ~= "PALADIN" then return end
    if HasAction(slot) then
      print("ForeverTweaks: the G button is not empty; drag Judge Cycle there from /macro")
    else
      PickupMacro(GetMacroIndexByName("Judge Cycle")) PlaceAction(slot) ClearCursor()
      print("ForeverTweaks: Judge Cycle placed on G")
    end
    ForeverTweaksDB.judgeCycleG[me] = true
  end)
end)

-- Addons with custom minimap buttons that Leatrix Plus cannot hide. Re-register them as standard LibDBIcon
-- buttons (Leatrix shows those on hover) and hide the originals. No icon given: the original's icon is used.
local WRAP = {
  { "FollowTheArrowMinimapButton", "Follow The Arrow" },
  { "WeatherForecastMinimapButton", "Weather Forecast" },
  { "HappyCamperMinimapButton", "Happy Camper" },
  { "PlateSCTMinimapButton", "PlateSCT" },
  { "WidsithRecordingIcon", "Widsith", "Interface\\AddOns\\Widsith\\media\\flame" },
  { "OneKeyFishingMinimapButton", "One Key Fishing", "Interface\\Icons\\Trade_Fishing" },
  { "MailworthyMinimapButton", "Mailworthy", "Interface\\AddOns\\Mailworthy\\Textures\\Icon" },
  { "MekkaBoyMinimapButton", "MekkaBoy", "Interface\\AddOns\\MekkaBoy\\Art\\icon.tga" },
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

-- GearedForever on demand (2026-11-20): its .toc is LoadOnDemand (patched by Update-ForeverAddons.ps1). /geared or /gf
-- loads it, replays the login setup it missed (class, item tooltips, minimap button), then runs the command.
-- It stays loaded until the next /reload.
SLASH_GEAREDFOREVER1 = "/geared"
SLASH_GEAREDFOREVER2 = "/gf"
local gearedStub
gearedStub = function(msg)
  if not C_AddOns.IsAddOnLoaded("GearedForever") then
    local before = {}
    local registered = GetFramesRegisteredForEvent
    if registered then for _, fr in ipairs({ registered("PLAYER_LOGIN") }) do before[fr] = true end end
    local ok, why = C_AddOns.LoadAddOn("GearedForever")
    if not ok then print("|cff99e6f2ForeverTweaks|r could not load GearedForever: " .. tostring(why)) return end
    if registered then
      for _, fr in ipairs({ registered("PLAYER_LOGIN") }) do
        local onEvent = not before[fr] and fr:GetScript("OnEvent")
        if onEvent then pcall(onEvent, fr, "PLAYER_LOGIN") end
      end
    end
  end
  local cmd = SlashCmdList.GEAREDFOREVER
  if cmd and cmd ~= gearedStub then cmd(msg) end
end
SlashCmdList.GEAREDFOREVER = gearedStub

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
  step("stance bar", function() place(M:GetRegisteredSystemFrame(AB, IDX.StanceBar), "BOTTOM", -301, 19 + 2 * (BAR_H + GAP)) end)
  step("save", function() M:SaveLayoutChanges() end)
  step("close edit mode", function() HideUIPanel(M) end)

  -- Addon frames: saved positions, applied by each addon on /reload. CENTER offsets; screen bottom is -600.
  step("BetterSwingTimer", function() BetterSwingTimerDB.point, BetterSwingTimerDB.offsetX, BetterSwingTimerDB.offsetY = "CENTER", 0, -425 end)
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
