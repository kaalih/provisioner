-- Provisioner core, Ahead: pure Lua 5.1, no WoW API. Adds questions to
-- ns.Core (loaded after Core.lua).
--
-- Ahead is what a quest Requirement's objectives ask of the character out in
-- the world, shown in the zone where it is done: "Collect 0/3 Roc Gizzard
-- from Roc for Rhapsody's Kalimdor Kocktail" while standing in Tanaris with
-- that quest in the log, or "Collect 0/2 Bolt of Runecloth" for a later step
-- before it is reached. It covers every quest Requirement of a Tracked Goal
-- that has objectives and is not turned in yet: in the quest log, ready to
-- pick up (its gates are met), or a later step whose earlier steps aren't
-- done yet.
--
-- Objective shape (on a quest Requirement, see Data/Dungeons.lua):
--   req.objectives = { { type = "item", item, itemName, count, questOnly (drops only with the quest),
--                        where = { { zone, from = { mob or object name, ... } } } },
--                      { type = "kill", npc, npcName, count, where = { { zone } } } }
--   req.objectiveText: the quest log's objective line.
--
-- What can't be done before the quest is in the log isn't shown until it
-- is: kills only count with the quest, and a questOnly item (a quest item)
-- only drops with it. Before that, Ahead lists only items that can be
-- gathered and kept, such as a drop anyone can loot.
--
-- Gates: class, race, faction, profession and questsNotDone apply as usual.
-- questsDone doesn't (that is what makes a step "later"), and minLevel is
-- eased by AHEAD_LEVELS so a character hears about a step a few levels
-- before it opens. An item objective already held in full is left out.

local _, ns = ...
ns = ns or {}
local Core = ns.Core or {}

Core.AHEAD_LEVELS = 5

Core.IN_LOG, Core.NEXT, Core.LATER = "inLog", "next", "later"

local function heldCount(snapshot, itemId)
  return ((snapshot.items or {})[itemId] or 0) + ((snapshot.bank or {})[itemId] or 0)
end

-- The gates that still apply ahead of time: every gate but questsDone, with
-- minLevel eased by AHEAD_LEVELS.
local function aheadGatesMet(req, snapshot, plan)
  local gates = req.gates
  if not gates then
    return true
  end
  local eased = {}
  for k, v in pairs(gates) do
    eased[k] = v
  end
  eased.questsDone = nil
  if eased.minLevel then
    eased.minLevel = eased.minLevel - Core.AHEAD_LEVELS
  end
  return Core.gatesMet({ gates = eased }, snapshot, plan)
end

local function joinOr(names)
  if #names <= 1 then
    return names[1] or "?"
  end
  return table.concat(names, ", ", 1, #names - 1) .. " or " .. names[#names]
end

local function zonesText(where)
  local zones = {}
  for _, w in ipairs(where or {}) do
    zones[#zones + 1] = w.zone
  end
  return joinOr(zones)
end

local function whereIn(where, zone)
  for _, w in ipairs(where or {}) do
    if w.zone == zone then
      return w
    end
  end
  return nil
end

--- The line for one Ahead row, as Daniel asked for it: "Collect 0/3 Roc
--- Gizzard from Roc or Fire Roc for Rhapsody's Kalimdor Kocktail" or "Kill
--- 10 Mosshide Gnoll for <quest>". zone narrows "from" to the mobs there;
--- without one the zones are named instead.
function Core.aheadText(row, zone)
  local text
  if row.type == "item" then
    local count = row.count and ((row.have or 0) .. "/" .. row.count .. " ") or ""
    text = "Collect " .. count .. (row.itemName or "?")
    local here = zone and whereIn(row.where, zone)
    if here and here.from and #here.from > 0 then
      text = text .. " from " .. joinOr(here.from)
    elseif not here then
      text = text .. " in " .. zonesText(row.where)
    end
  else
    text = "Kill " .. (row.count and (row.count .. " ") or "") .. (row.npcName or "?")
    if not (zone and whereIn(row.where, zone)) then
      text = text .. " in " .. zonesText(row.where)
    end
  end
  return text .. " for " .. (row.questName or "?")
end

--- Where the row's quest stands, for the line under it: in the log, to pick
--- up now (and from whom), or a later step and what comes before it. A quest
--- item not in the log yet gets "drops only with the quest".
function Core.aheadDetail(row)
  local text
  if row.stage == Core.IN_LOG then
    text = "In your quest log"
  else
    local giver = row.giver and (row.giver.npc and (row.giver.npc .. ", " .. row.giver.zone) or row.giver.zone)
    if row.stage == Core.NEXT then
      text = "Pick it up first" .. (giver and (": " .. giver) or "")
    else
      text = "Later step" .. (row.after and (", after " .. row.after) or "")
      if giver then
        text = text .. "; from " .. giver
      end
    end
  end
  return text
end

local function questNames(goal)
  local names = {}
  for _, req in ipairs(goal.requirements or {}) do
    if req.kind == "quest" then
      names[req.quest] = req.questName
    end
  end
  return names
end

local function firstGiver(sources)
  for _, source in ipairs(sources) do
    if source.type ~= "drop" and source.zone then
      return source
    end
  end
  return nil
end

-- The Ahead rows of one quest Requirement, or none.
local function rowsFor(goal, req, names, snapshot, plan, includeHeld)
  local rows = {}
  if req.kind ~= "quest" or not req.objectives then
    return rows
  end
  local completed = (snapshot.completedQuests or {})[req.quest] == true
  local inLog = (snapshot.questLog or {})[req.quest] == true
  local marked = plan and plan.markedDone and plan.markedDone[req.id]
  if completed or (marked and not inLog) or not aheadGatesMet(req, snapshot, plan) then
    return rows
  end
  local stage
  if inLog then
    stage = Core.IN_LOG
  elseif Core.gatesMet(req, snapshot, plan) then
    stage = Core.NEXT
  else
    stage = Core.LATER
  end
  local after
  if stage == Core.LATER then
    for _, questId in ipairs((req.gates or {}).questsDone or {}) do
      if not (snapshot.completedQuests or {})[questId] then
        after = names[questId] or after
        break
      end
    end
  end
  local sources = Core.sourcesFor(req, snapshot)
  for index, objective in ipairs(req.objectives) do
    if inLog or (objective.type == "item" and not objective.questOnly) then
      local row = {
        id = req.id .. "#" .. index,
        requirementId = req.id,
        goalId = goal.id,
        goalName = goal.name,
        quest = req.quest,
        questName = req.questName,
        objectiveText = req.objectiveText,
        stage = stage,
        after = after,
        giver = firstGiver(sources),
        waypoint = stage ~= Core.IN_LOG and Core.waypointFor(sources, snapshot.zone) or nil,
        type = objective.type,
        item = objective.item,
        itemName = objective.itemName,
        npc = objective.npc,
        npcName = objective.npcName,
        count = objective.count,
        questOnly = objective.questOnly,
        where = objective.where,
      }
      local keep = true
      if objective.type == "item" then
        row.have = math.min(heldCount(snapshot, objective.item), objective.count or 1)
        row.held = row.have >= (objective.count or 1)
        keep = includeHeld or not row.held
      end
      if keep then
        rows[#rows + 1] = row
      end
    end
  end
  return rows
end

--- Ahead for every Tracked Goal: { [goalId] = { rows } }, each row
--- { id, requirementId, goalId, goalName, quest, questName, objectiveText,
--- stage, after, giver, waypoint, type, item, itemName, npc, npcName, count,
--- have, held, questOnly, where }. zone, when given, keeps only the rows with
--- something to do in that zone. Item rows already held in full are left
--- out unless includeHeld (the item tooltip and keep warning want them).
--- Goals with no rows are left out.
function Core.ahead(data, snapshot, plan, zone, includeHeld)
  local result = {}
  for _, goal in ipairs(data.goals or {}) do
    if Core.planEntry(goal, snapshot, plan).tracked then
      local names = questNames(goal)
      local rows = {}
      for _, req in ipairs(goal.requirements or {}) do
        for _, row in ipairs(rowsFor(goal, req, names, snapshot, plan, includeHeld)) do
          if zone == nil or whereIn(row.where, zone) then
            rows[#rows + 1] = row
          end
        end
      end
      if #rows > 0 then
        result[goal.id] = rows
      end
    end
  end
  return result
end

--- The item ids Ahead counts, for the snapshot: { [itemId] = true }.
function Core.aheadItems(data)
  local items = {}
  for _, goal in ipairs(data.goals or {}) do
    for _, req in ipairs(goal.requirements or {}) do
      for _, objective in ipairs(req.objectives or {}) do
        if objective.type == "item" then
          items[objective.item] = true
        end
      end
    end
  end
  return items
end

ns.Core = Core
return Core
