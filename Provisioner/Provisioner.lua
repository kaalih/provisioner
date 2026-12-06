-- Game layer: saved state, events and /prov. Builds the snapshot, asks the
-- core, and redraws the tracker; no UI change is made in combat.

local addonName, ns = ...

local Core, Snapshot, Tracker, PlanEditor, Banner, MapMarkers, Vendor, Trainer, ItemTooltip, KeepWarning =
  ns.Core, ns.Snapshot, ns.Tracker, ns.PlanEditor, ns.Banner, ns.MapMarkers, ns.Vendor, ns.Trainer, ns.ItemTooltip,
  ns.KeepWarning
local MinimapButton, SettingsPanel, ZoneWidget = ns.Minimap, ns.SettingsPanel, ns.ZoneWidget
local data = ns.Data
local watched = Core.watched(data)

local BAG_DEBOUNCE_SECONDS = 0.3

local pendingRefresh = false
local bagTimer

local function charDB()
  ProvisionerCharDB = ProvisionerCharDB or {}
  local db = ProvisionerCharDB
  db.plan = db.plan or {}
  db.plan.markedDone = db.plan.markedDone or {}
  db.plan.goals = db.plan.goals or {}
  db.plan.planned = db.plan.planned or {}
  db.collapsed = db.collapsed or {}
  db.bank = db.bank or {}
  return db
end

-- The Here filter and the zones bannered this session live in memory only.
local hereFilter = false
local banneredZones = {}

local function trackerAnswer()
  local db = charDB()
  local snapshot = Snapshot.build(watched, db.bank)
  local goals
  if hereFilter then
    goals = Core.here(data, snapshot, db.plan)
  else
    goals = Core.tracker(data, snapshot, db.plan)
  end
  return goals, db.collapsed, { here = hereFilter, zone = snapshot.zone }
end

-- Shows the zone banner if Here is not empty and this zone hasn't had one
-- this session. Never in combat: the zone is checked again when combat ends.
local function maybeBanner()
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  local snapshot = Snapshot.build(watched, db.bank)
  local banner = Core.banner(data, snapshot, db.plan, snapshot.zone, banneredZones)
  if banner then
    banneredZones[banner.zone] = true
    Banner.show(banner)
  end
end

local function planAnswer()
  local db = charDB()
  local snapshot = Snapshot.build(watched, db.bank)
  return Core.plan(data, snapshot, db.plan), Core.GROUPS, Core.professions(data, snapshot, db.plan)
end

-- Account-wide display settings, with their defaults.
local function settings()
  ProvisionerDB = ProvisionerDB or {}
  if ProvisionerDB.mapMarkers == nil then
    ProvisionerDB.mapMarkers = true
  end
  if ProvisionerDB.hereWidget == nil then
    ProvisionerDB.hereWidget = true
  end
  return ProvisionerDB
end

-- Map markers follow every change of the core's answer, map open or not.
local function updateMarkers()
  local db = charDB()
  local on = settings().mapMarkers
  MapMarkers.update(on and Core.mapMarkers(data, Snapshot.build(watched, db.bank), db.plan) or {}, on)
end

-- The Here widget follows every refresh, like the map markers.
local function updateWidget()
  local s = settings()
  if not s.hereWidget then
    ZoneWidget.hide()
    return
  end
  local db = charDB()
  ZoneWidget.render(Core.hereWidget(data, Snapshot.build(watched, db.bank), db.plan, db.collapsed), s.widgetFolded)
end

function ns.toggleWidgetFolded()
  if InCombatLockdown() then
    return
  end
  local s = settings()
  s.widgetFolded = not s.widgetFolded or nil
  updateWidget()
end

local merchantOpen = false

-- Windows that closed during combat keep our panels up until combat ends;
-- these note what to clear then.
local clearAfterCombat = {}

local trainerOpen = false
local questShown -- quest id of the open quest detail window

local function trainerAnswer()
  local db = charDB()
  return Core.trainerLines(data, Snapshot.build(watched, db.bank), db.plan, Trainer.read())
end

local function questAnswer()
  local db = charDB()
  return Core.questLine(data, Snapshot.build(watched, db.bank), db.plan, questShown)
end

local function vendorAnswer()
  local db = charDB()
  return Core.vendorMatches(data, Snapshot.build(watched, db.bank), db.plan, Vendor.read())
end

-- Redraws whichever windows are open. Goals the player never set follow the
-- suggestion, so learning or dropping a profession and levelling up (waking a
-- Snoozed Goal) update the Plan through this refresh with no editor open.
local function refresh()
  -- Every change that reaches refresh can change what a tooltip says.
  ItemTooltip.invalidate()
  if InCombatLockdown() then
    pendingRefresh = true
    return
  end
  pendingRefresh = false
  updateMarkers()
  updateWidget()
  if Tracker.isShown() then
    Tracker.render(trackerAnswer())
  end
  if PlanEditor.isShown() then
    PlanEditor.render(planAnswer())
  end
  if merchantOpen then
    Vendor.render(vendorAnswer())
    local db = charDB()
    KeepWarning.show(Core.keepItems(data, Snapshot.build(watched, db.bank), db.plan))
  end
  if trainerOpen then
    Trainer.render(trainerAnswer())
  end
  if questShown then
    Trainer.renderQuestLine(questAnswer())
  end
end

--- Buys the missing amount of one item at the open vendor. Called only from
--- a Buy button click; the vendor is read again so stock and counts are fresh.
function ns.vendorBuy(itemId)
  if InCombatLockdown() or not merchantOpen then
    return
  end
  for _, match in ipairs(vendorAnswer()) do
    if match.item == itemId then
      Vendor.buy(match)
      return
    end
  end
end

-- Paging and switching to the buyback tab redraw the merchant's item
-- buttons; redraw our highlights after them. A post-hook only.
if MerchantFrame_Update then
  hooksecurefunc("MerchantFrame_Update", function()
    if merchantOpen and not InCombatLockdown() then
      Vendor.redrawHighlights()
    end
  end)
end

local function openPlanEditor()
  if InCombatLockdown() then
    print("|cffffd100Provisioner:|r the Plan editor opens after combat.")
    return
  end
  PlanEditor.render(planAnswer())
end

function ns.setGoalStatus(goalId, status, level)
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  db.plan = Core.setGoalStatus(db.plan, goalId, status, level)
  refresh()
end

function ns.setPlannedProfession(name, planned)
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  if planned then
    db.plan = Core.addPlannedProfession(db.plan, name)
  else
    db.plan = Core.removePlannedProfession(db.plan, name)
  end
  refresh()
end

function ns.resetPlan()
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  db.plan = Core.resetToSuggested(db.plan)
  refresh()
end

local function open()
  if InCombatLockdown() then
    print("|cffffd100Provisioner:|r the tracker opens after combat.")
    pendingRefresh = true
    ns.openAfterCombat = true
    return
  end
  Tracker.render(trackerAnswer())
end

-- Bare /prov and a left-click on the minimap button.
local function toggleTracker()
  if Tracker.isShown() then
    if not InCombatLockdown() then
      Tracker.hide()
    end
  else
    open()
  end
end

function ns.toggleHere()
  if InCombatLockdown() then
    return
  end
  hereFilter = not hereFilter
  refresh()
end

--- Opens the tracker filtered to Here (from the banner).
function ns.openHere()
  if InCombatLockdown() then
    return
  end
  hereFilter = true
  Tracker.render(trackerAnswer())
end

function ns.toggleGoal(goalId)
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  db.collapsed[goalId] = not db.collapsed[goalId] or nil
  refresh()
end

--- Marks a Requirement done by hand from the tracker.
function ns.markDone(requirementId)
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  db.plan = Core.markDone(db.plan, requirementId)
  refresh()
end

-- The bank cache is refreshed whenever the bank is open, tracker shown or not,
-- and saved per character so it survives across sessions.
local bankOpen = false

local function refreshBankCache()
  charDB().bank = Snapshot.bankCounts(watched)
end

local function debouncedRefresh()
  if bagTimer then
    bagTimer:Cancel()
  end
  bagTimer = C_Timer.NewTimer(BAG_DEBOUNCE_SECONDS, function()
    bagTimer = nil
    refresh()
  end)
end

local events = CreateFrame("Frame")
-- Registered one by one in pcall: a modern client throws on an event name it
-- doesn't know, and Forever may lack or rename some of these.
for _, event in ipairs({
  "ADDON_LOADED",
  "BAG_UPDATE_DELAYED",
  "QUEST_ACCEPTED",
  "QUEST_TURNED_IN",
  "QUEST_REMOVED",
  "PLAYER_LEVEL_UP",
  "SKILL_LINES_CHANGED",
  "LEARNED_SPELL_IN_TAB",
  "LEARNED_SPELL_IN_SKILL_LINE",
  "BANKFRAME_OPENED",
  "BANKFRAME_CLOSED",
  "PLAYERBANKSLOTS_CHANGED",
  "ZONE_CHANGED_NEW_AREA",
  "PLAYER_ENTERING_WORLD",
  "PLAYER_REGEN_ENABLED",
  "TRAINER_SHOW",
  "TRAINER_UPDATE",
  "TRAINER_CLOSED",
  "QUEST_DETAIL",
  "QUEST_FINISHED",
  "MERCHANT_SHOW",
  "MERCHANT_UPDATE",
  "MERCHANT_CLOSED",
}) do
  pcall(events.RegisterEvent, events, event)
end

events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 == addonName then
      settings()
      charDB()
      ItemTooltip.settings()
      -- Each piece is set up on its own, so one client API Forever lacks
      -- can't take the others down with it.
      local function setup(what, fn)
        local ok, err = pcall(fn)
        if not ok then
          print("|cffff4040Provisioner:|r " .. what .. " could not be set up: " .. tostring(err))
        end
      end
      setup("item tooltips", function()
        ItemTooltip.setup(function()
          local db = charDB()
          return Core.tooltipIndex(data, Snapshot.build(watched, db.bank), db.plan)
        end)
      end)
      setup("the minimap button", function()
        MinimapButton.setup(settings(), {
          toggleTracker = toggleTracker,
          openPlanEditor = openPlanEditor,
        })
      end)
      setup("the Here widget", function()
        ZoneWidget.setup(settings())
      end)
      setup("the settings panel", function()
        SettingsPanel.setup({
          settings = settings,
          tooltipSettings = ItemTooltip.settings,
          refresh = refresh,
          openTracker = open,
          openPlanEditor = openPlanEditor,
        })
      end)
      local problems = ns.DataCheck.check(data)
      if #problems > 0 then
        print("|cffff4040Provisioner:|r curated data has " .. #problems .. " problem(s); first: " .. problems[1])
      end
    end
  elseif event == "BANKFRAME_OPENED" then
    bankOpen = true
    refreshBankCache()
    refresh()
  elseif event == "TRAINER_SHOW" then
    trainerOpen = true
    -- The trainer UI may load on demand in response to this event; draw on
    -- the next frame so the panel can anchor to it.
    C_Timer.After(0, refresh)
  elseif event == "TRAINER_UPDATE" then
    debouncedRefresh()
  elseif event == "TRAINER_CLOSED" then
    trainerOpen = false
    if InCombatLockdown() then
      clearAfterCombat.trainer = true
    else
      Trainer.clear()
    end
  elseif event == "QUEST_DETAIL" then
    questShown = GetQuestID and GetQuestID() or nil
    refresh()
  elseif event == "QUEST_FINISHED" then
    questShown = nil
    if InCombatLockdown() then
      clearAfterCombat.quest = true
    else
      Trainer.clearQuestLine()
    end
  elseif event == "MERCHANT_SHOW" then
    merchantOpen = true
    refresh()
  elseif event == "MERCHANT_UPDATE" then
    debouncedRefresh()
  elseif event == "MERCHANT_CLOSED" then
    merchantOpen = false
    if InCombatLockdown() then
      clearAfterCombat.merchant = true
    else
      Vendor.clear()
      KeepWarning.clear()
    end
  elseif event == "BANKFRAME_CLOSED" then
    bankOpen = false
  elseif event == "PLAYERBANKSLOTS_CHANGED" then
    if bankOpen then
      refreshBankCache()
      debouncedRefresh()
    end
  elseif event == "BAG_UPDATE_DELAYED" then
    -- Moving items between bags and bank changes both counts.
    if bankOpen then
      refreshBankCache()
    end
    debouncedRefresh()
  elseif event == "PLAYER_LEVEL_UP" then
    Snapshot.noteLevel(arg1)
    refresh()
  elseif event == "QUEST_TURNED_IN" then
    Snapshot.noteTurnedIn(arg1)
    refresh()
  elseif event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_ENTERING_WORLD" then
    if not InCombatLockdown() then
      Banner.hide()
    end
    maybeBanner()
    refresh()
  elseif event == "PLAYER_REGEN_ENABLED" then
    if clearAfterCombat.merchant and not merchantOpen then
      Vendor.clear()
      KeepWarning.clear()
    end
    if clearAfterCombat.trainer and not trainerOpen then
      Trainer.clear()
    end
    if clearAfterCombat.quest and not questShown then
      Trainer.clearQuestLine()
    end
    clearAfterCombat = {}
    Banner.hideIfExpired()
    maybeBanner()
    if ns.openAfterCombat then
      ns.openAfterCombat = nil
      open()
    elseif pendingRefresh then
      refresh()
    end
  else
    refresh()
  end
end)

SLASH_PROVISIONER1 = "/prov"
SLASH_PROVISIONER2 = "/provisioner"
SlashCmdList.PROVISIONER = function(msg)
  if msg and msg:lower():match("^%s*markers%s*$") then
    if InCombatLockdown() then
      print("|cffffd100Provisioner:|r try again after combat.")
      return
    end
    local db = settings()
    db.mapMarkers = not db.mapMarkers
    print("|cffffd100Provisioner:|r map markers " .. (db.mapMarkers and "on" or "off") .. ".")
    refresh()
    return
  end
  if msg and msg:lower():match("^%s*widget%s*$") then
    if InCombatLockdown() then
      print("|cffffd100Provisioner:|r try again after combat.")
      return
    end
    local db = settings()
    db.hereWidget = not db.hereWidget
    print("|cffffd100Provisioner:|r Here widget " .. (db.hereWidget and "on" or "off") .. ".")
    refresh()
    return
  end
  local recordArg = msg and msg:lower():match("^%s*record%s*(%a*)%s*$")
  if recordArg then
    ns.Recorder.command(recordArg)
    return
  end
  if msg and msg:lower():match("^%s*settings%s*$") then
    SettingsPanel.open()
    return
  end
  if msg and msg:lower():match("^%s*minimap%s*$") then
    if not MinimapButton.setHidden(not MinimapButton.isHidden()) then
      print("|cffffd100Provisioner:|r try again after combat.")
      return
    end
    print("|cffffd100Provisioner:|r minimap button " .. (MinimapButton.isHidden() and "hidden" or "shown") .. ".")
    return
  end
  local tooltipArg = msg and msg:lower():match("^%s*tooltips?%s*(%a*)%s*$")
  if tooltipArg then
    ItemTooltip.command(tooltipArg)
    return
  end
  if msg and msg:lower():match("^%s*skills%s*$") then
    -- In-game check that skill lines are read on this client.
    local skills = Snapshot.build(watched, charDB().bank).skills
    local parts = {}
    for name, line in pairs(skills) do
      parts[#parts + 1] = name .. " " .. line.rank .. "/" .. line.max
    end
    table.sort(parts)
    print("|cffffd100Provisioner skills:|r " .. (#parts > 0 and table.concat(parts, ", ") or "none found"))
    return
  end
  if msg and msg:lower():match("^%s*plan%s*$") then
    if PlanEditor.isShown() then
      if not InCombatLockdown() then
        PlanEditor.hide()
      end
    else
      openPlanEditor()
    end
    return
  end
  if msg and msg:lower():match("^%s*undone%s*$") then
    charDB().plan.markedDone = {}
    print("|cffffd100Provisioner:|r cleared every Requirement you marked done.")
    refresh()
    return
  end
  toggleTracker()
end
