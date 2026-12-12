-- Provisioner core, the Plan editor's view: pure Lua 5.1, no WoW API. Loaded
-- after Core.lua and adds Core.planTabs to ns.Core.

local _, ns = ...
ns = ns or {}

local Core = ns.Core

local DUNGEONS = "Dungeons"
local PROFESSIONS = "Professions"

-- A Goal's level range: an explicit levelRange = { min, max } on the Goal,
-- else the range of its Requirements' minimum levels. nil when neither says.
local function levelRange(goal)
  if goal.levelRange then
    return goal.levelRange[1], goal.levelRange[2] or goal.levelRange[1]
  end
  local low, high
  for _, req in ipairs(goal.requirements or {}) do
    local level = req.gates and req.gates.minLevel
    if level then
      low = (low == nil or level < low) and level or low
      high = (high == nil or level > high) and level or high
    end
  end
  return low, high
end

-- A dungeon Goal that only the other faction can do.
local function otherFaction(goal, snapshot)
  local faction = goal.suggestWhen and goal.suggestWhen.faction
  return faction ~= nil and snapshot.faction ~= nil and faction ~= snapshot.faction
end

-- The Requirements of one Goal that are not Done, split into available
-- (every gate met) rows and a count of later ones, whatever the Goal status.
local function nextRequirements(goal, snapshot, plan)
  local available, later = {}, 0
  local chain = Core.chainCounts(goal)
  for _, req in ipairs(goal.requirements or {}) do
    if not Core.isDone(req, snapshot, plan) then
      local logQuest, inLog = Core.questFor(req, snapshot)
      local active = req.kind == "quest" and inLog
      if active or Core.gatesMet(req, snapshot, plan) then
        local sources = Core.sourcesFor(req, snapshot)
        available[#available + 1] = {
          requirementId = req.id,
          logQuest = logQuest,
          inLog = inLog,
          kind = req.kind,
          action = active and "Active" or Core.actionFor(req, sources),
          active = active,
          chainAfter = req.kind == "quest" and chain[req.quest] or nil,
          name = Core.nameFor(req),
          quantity = req.quantity,
          purpose = req.purpose,
          sources = sources,
          waypoint = Core.waypointFor(active and { req.turnIn } or sources, snapshot.zone),
          turnIn = active and req.turnIn or nil,
        }
      else
        later = later + 1
      end
    end
  end
  return available, later
end

local function byLevel(a, b)
  local aLow, bLow = a.levelMin or math.huge, b.levelMin or math.huge
  if aLow ~= bLow then
    return aLow < bLow
  end
  local aHigh, bHigh = a.levelMax or math.huge, b.levelMax or math.huge
  if aHigh ~= bHigh then
    return aHigh < bHigh
  end
  if a.name ~= b.name then
    return a.name < b.name
  end
  return a.order < b.order
end

--- What the Plan editor shows: one tab per group in Core.GROUPS order,
--- { group, goals = { entry, ... } }, and on the Professions tab also
--- professions (Core.professions's answer). Each entry is Core.plan's entry
--- plus levelMin and levelMax, available (the Requirements not Done whose
--- gates are met, as { requirementId, kind, action, name, quantity, purpose,
--- sources, waypoint, logQuest, inLog, active, chainAfter }) and later (how many not Done still wait on a gate).
--- Goals keep data order, except Dungeons: sorted by level range then name,
--- and only the character's faction's.
function Core.planTabs(data, snapshot, plan)
  local entries = {}
  for i, goal in ipairs(data.goals or {}) do
    if not (goal.group == DUNGEONS and otherFaction(goal, snapshot)) then
      local entry = Core.planEntry(goal, snapshot, plan)
      entry.order = i
      entry.levelMin, entry.levelMax = levelRange(goal)
      entry.available, entry.later = nextRequirements(goal, snapshot, plan)
      entries[#entries + 1] = entry
    end
  end
  local tabs = {}
  for _, group in ipairs(Core.GROUPS) do
    local goals = {}
    for _, entry in ipairs(entries) do
      if entry.group == group then
        goals[#goals + 1] = entry
      end
    end
    if group == DUNGEONS then
      table.sort(goals, byLevel)
    end
    local tab = { group = group, goals = goals }
    if group == PROFESSIONS then
      tab.professions = Core.professions(data, snapshot, plan)
    end
    tabs[#tabs + 1] = tab
  end
  return tabs
end

ns.Core = Core
return Core
