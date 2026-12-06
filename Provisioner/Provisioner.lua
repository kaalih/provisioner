-- Game layer: saved state, events and /prov. Builds the snapshot, asks the
-- core, and redraws the tracker; no UI change is made in combat.

local addonName, ns = ...

local Core, Snapshot, Tracker = ns.Core, ns.Snapshot, ns.Tracker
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
  db.collapsed = db.collapsed or {}
  return db
end

local function refresh()
  if not Tracker.isShown() then
    return
  end
  if InCombatLockdown() then
    pendingRefresh = true
    return
  end
  pendingRefresh = false
  local db = charDB()
  Tracker.render(Core.tracker(data, Snapshot.build(watched), db.plan), db.collapsed)
end

local function open()
  if InCombatLockdown() then
    print("|cffffd100Provisioner:|r the tracker opens after combat.")
    pendingRefresh = true
    ns.openAfterCombat = true
    return
  end
  local db = charDB()
  Tracker.render(Core.tracker(data, Snapshot.build(watched), db.plan), db.collapsed)
end

function ns.toggleGoal(goalId)
  if InCombatLockdown() then
    return
  end
  local db = charDB()
  db.collapsed[goalId] = not db.collapsed[goalId] or nil
  refresh()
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
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("QUEST_ACCEPTED")
events:RegisterEvent("QUEST_TURNED_IN")
events:RegisterEvent("QUEST_REMOVED")
events:RegisterEvent("PLAYER_LEVEL_UP")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("PLAYER_REGEN_ENABLED")

events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" then
    if arg1 == addonName then
      ProvisionerDB = ProvisionerDB or {}
      charDB()
    end
  elseif event == "BAG_UPDATE_DELAYED" then
    debouncedRefresh()
  elseif event == "QUEST_TURNED_IN" then
    Snapshot.noteTurnedIn(arg1)
    refresh()
  elseif event == "PLAYER_REGEN_ENABLED" then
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
SlashCmdList.PROVISIONER = function()
  if Tracker.isShown() then
    if not InCombatLockdown() then
      Tracker.hide()
    end
  else
    open()
  end
end
