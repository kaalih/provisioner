-- Provisioner core: pure Lua 5.1, no WoW API.
--
-- Every question takes the curated data, a character snapshot and the saved
-- Plan state, and returns plain tables. The core holds no hidden state.
--
-- Snapshot shape (built by the game layer):
--   { class = "WARLOCK", faction = "Alliance", level = 40, zone = "Stormwind City",
--     completedQuests = { [questId] = true }, questLog = { [questId] = true },
--     items = { [itemId] = count } }
--
-- Plan state shape (per-character SavedVariables):
--   { markedDone = { [requirementId] = true } }

local _, ns = ...
ns = ns or {}

local Core = {}

local NEEDED, HELD, DONE = "Needed", "Held", "Done"
Core.NEEDED, Core.HELD, Core.DONE = NEEDED, HELD, DONE

local function isDone(req, snapshot, plan)
  if plan and plan.markedDone and plan.markedDone[req.id] then
    return true
  end
  local when = req.doneWhen
  if when and when.questTurnedIn then
    return (snapshot.completedQuests or {})[when.questTurnedIn] == true
  end
  return false
end

local function heldCount(snapshot, itemId)
  return (snapshot.items or {})[itemId] or 0
end

local function hasVendorSource(req)
  for _, source in ipairs(req.sources or {}) do
    if source.type == "vendor" then
      return true
    end
  end
  return false
end

local function actionFor(req)
  if req.kind == "item" then
    if hasVendorSource(req) then
      return "Buy"
    end
    return "Get"
  end
  return nil
end

-- Goals in Plan order. For the tracer bullet every Goal in the data is
-- Tracked; Plan editing and Suggested Goals come in later tickets.
local function trackedGoals(data)
  return data.goals or {}
end

-- Evaluates every Requirement of every Tracked Goal, filling held items in a
-- stable order (Goal order, then Requirement order) so the Needed/Held split
-- is deterministic when the held count is short.
local function evaluate(data, snapshot, plan)
  local remaining = {}
  local goals = {}
  for _, goal in ipairs(trackedGoals(data)) do
    local rows = {}
    local reached = true
    for _, req in ipairs(goal.requirements or {}) do
      local row = {
        requirementId = req.id,
        goalId = goal.id,
        goalName = goal.name,
        kind = req.kind,
        action = actionFor(req),
        item = req.item,
        itemName = req.itemName,
        quantity = req.quantity,
        purpose = req.purpose,
        sources = req.sources or {},
      }
      if isDone(req, snapshot, plan) then
        row.phase = DONE
      else
        reached = false
        if req.kind == "item" then
          if remaining[req.item] == nil then
            remaining[req.item] = heldCount(snapshot, req.item)
          end
          local have = math.min(remaining[req.item], req.quantity)
          remaining[req.item] = remaining[req.item] - have
          row.have = have
          row.phase = (have >= req.quantity) and HELD or NEEDED
        else
          row.phase = NEEDED
        end
      end
      rows[#rows + 1] = row
    end
    goals[#goals + 1] = { id = goal.id, name = goal.name, group = goal.group, reached = reached, requirements = rows }
  end
  return goals
end

--- Every Tracked Goal with all its Requirements and their Phase.
function Core.goals(data, snapshot, plan)
  return evaluate(data, snapshot, plan)
end

--- What the tracker shows: Goals not yet reached, each with its Requirements
--- that are not Done (Needed or Held), in Plan order.
function Core.tracker(data, snapshot, plan)
  local result = {}
  for _, goal in ipairs(evaluate(data, snapshot, plan)) do
    if not goal.reached then
      local rows = {}
      for _, row in ipairs(goal.requirements) do
        if row.phase ~= DONE then
          rows[#rows + 1] = row
        end
      end
      result[#result + 1] = { id = goal.id, name = goal.name, group = goal.group, requirements = rows }
    end
  end
  return result
end

--- Whether a Goal is reached: all its Requirements are Done.
function Core.isGoalReached(data, snapshot, plan, goalId)
  for _, goal in ipairs(evaluate(data, snapshot, plan)) do
    if goal.id == goalId then
      return goal.reached
    end
  end
  return false
end

--- The Shopping list: per item, the summed quantity of every Requirement that
--- is not Done across all Tracked Goals, the held count and what is missing.
--- Returns { [itemId] = { item, itemName, total, held, missing } }.
function Core.shoppingList(data, snapshot, plan)
  local list = {}
  for _, goal in ipairs(trackedGoals(data)) do
    for _, req in ipairs(goal.requirements or {}) do
      if req.kind == "item" and not isDone(req, snapshot, plan) then
        local entry = list[req.item]
        if not entry then
          entry = { item = req.item, itemName = req.itemName, total = 0, held = heldCount(snapshot, req.item) }
          list[req.item] = entry
        end
        entry.total = entry.total + req.quantity
      end
    end
  end
  for _, entry in pairs(list) do
    entry.missing = math.max(0, entry.total - entry.held)
  end
  return list
end

--- The item and quest ids the game layer must put in the snapshot.
--- Returns { items = { [itemId] = true }, quests = { [questId] = true } }.
function Core.watched(data)
  local items, quests = {}, {}
  for _, goal in ipairs(data.goals or {}) do
    for _, req in ipairs(goal.requirements or {}) do
      if req.kind == "item" then
        items[req.item] = true
      end
      if req.doneWhen and req.doneWhen.questTurnedIn then
        quests[req.doneWhen.questTurnedIn] = true
      end
    end
  end
  return { items = items, quests = quests }
end

ns.Core = Core
return Core
