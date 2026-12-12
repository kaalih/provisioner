-- Provisioner core: pure Lua 5.1, no WoW API.
--
-- Every question takes the curated data, a character snapshot and the saved
-- Plan state, and returns plain tables. The core holds no hidden state.
--
-- Snapshot shape (built by the game layer):
--   { class = "WARLOCK", race = "Human", faction = "Alliance", level = 40, zone = "Stormwind City",
--     completedQuests = { [questId] = true }, questLog = { [questId] = true },
--     items = { [itemId] = count },          -- bags
--     bank = { [itemId] = count },           -- cached on the last bank visit
--     skills = { [skillName] = { rank = 150, max = 225, kind = "secondary" } }, -- professions, weapon skills, riding only
--     spells = { [spellId] = true } }        -- known spells and trainings
--
-- Plan state shape (per-character SavedVariables):
--   { goals = { [goalId] = { status = "Tracked" | "Snoozed" | "Untracked", level = 30 } },
--     planned = { [professionName] = true },  -- Planned professions
--     markedDone = { [requirementId] = true } }
-- Only Goals the player set are in plan.goals; every other Goal follows the
-- Suggested Goals as the character changes.
--
-- race is the race file token, UnitRace's second return ("Scourge" for Undead).
--
-- Goal shape: { id, name, group, suggestWhen = { class, race, faction, profession },
--   requirements }. A Goal is suggested when every suggestWhen field is met
--   (class and race: one or a list; profession: a learned skill line by name).
--
-- Requirement kinds and their Done rules:
--   item     { item, itemName, quantity, doneWhen = { questTurnedIn = id } }
--            Done when doneWhen holds, else Held when the held count covers it.
--   quest    { quest, questName, turnIn }: Active while the quest is in the
--            quest log, Done once it is completed (turned in). turnIn is
--            where it is handed in ({ type = "turnin", npc, zone, x, y } or
--            { type = "turnin", npc, note }); Active rows show it and point
--            their waypoint at it.
--   training { trainingName, doneWhen = { spellKnown = id } or
--              { skill = name, max = n } (skill line known, with a maximum of
--              at least n when given) }: Done once known.
--   Every Requirement has Sources: { type = "vendor" | "trainer" | "questgiver",
--   zone, faction = "Alliance" | "Horde" | "Neutral", npc, npcId, x, y } or
--   { type = "drop", note }. Rows list only the Sources the character's
--   faction can use.
--   Quest pickups and trainings are never Held; only quest pickups are Active. A Requirement marked done by
--   the player is Done.
--
-- Gates (req.gates, all optional, all hard; a Requirement whose gates are not
-- met is left out of the tracker and the Shopping list):
--   { minLevel = 20, class = "WARLOCK" or { "WARLOCK", "MAGE" },
--     race = "Dwarf" or { "Dwarf", "Human" }, faction = "Alliance", profession = { name = "Cooking", skill = 225 },
--     questsDone = { id, ... }, questsNotDone = { id, ... } }

local _, ns = ...
ns = ns or {}

local Core = {}

local NEEDED, HELD, ACTIVE, DONE = "Needed", "Held", "Active", "Done"
Core.NEEDED, Core.HELD, Core.ACTIVE, Core.DONE = NEEDED, HELD, ACTIVE, DONE

local function questCompleted(snapshot, questId)
  return (snapshot.completedQuests or {})[questId] == true
end

local function questAccepted(snapshot, questId)
  return (snapshot.questLog or {})[questId] == true
end

local function skillLine(snapshot, name)
  return (snapshot.skills or {})[name]
end

local function trainingKnown(snapshot, when)
  if when.spellKnown then
    return (snapshot.spells or {})[when.spellKnown] == true
  end
  if when.skill then
    local line = skillLine(snapshot, when.skill)
    return line ~= nil and (when.max == nil or (line.max or 0) >= when.max)
  end
  return false
end

local function isDone(req, snapshot, plan)
  if plan and plan.markedDone and plan.markedDone[req.id] then
    return true
  end
  if req.kind == "quest" then
    return questCompleted(snapshot, req.quest)
  end
  local when = req.doneWhen
  if not when then
    return false
  end
  if req.kind == "training" then
    return trainingKnown(snapshot, when)
  end
  if when.questTurnedIn then
    return questCompleted(snapshot, when.questTurnedIn)
  end
  return false
end
Core.isDone = isDone

local function oneOf(value, allowed)
  if type(allowed) ~= "table" then
    return value == allowed
  end
  for _, v in ipairs(allowed) do
    if v == value then
      return true
    end
  end
  return false
end

-- A Planned profession counts only while the character hasn't learned it;
-- once learned, its real skill applies. The plan entry itself is kept.
local function plannedOnly(snapshot, plan, name)
  return ((plan or {}).planned or {})[name] == true and skillLine(snapshot, name) == nil
end

--- Whether every gate of a Requirement is met. All gates are hard, except
--- that a Planned profession skips its profession skill gate.
local function gatesMet(req, snapshot, plan)
  local gates = req.gates
  if not gates then
    return true
  end
  if gates.minLevel and (snapshot.level or 0) < gates.minLevel then
    return false
  end
  if gates.class and not oneOf(snapshot.class, gates.class) then
    return false
  end
  if gates.race and not oneOf(snapshot.race, gates.race) then
    return false
  end
  if gates.faction and snapshot.faction ~= gates.faction then
    return false
  end
  if gates.profession and not plannedOnly(snapshot, plan, gates.profession.name) then
    local line = skillLine(snapshot, gates.profession.name)
    if not line or (line.rank or 0) < (gates.profession.skill or 0) then
      return false
    end
  end
  for _, questId in ipairs(gates.questsDone or {}) do
    if not questCompleted(snapshot, questId) then
      return false
    end
  end
  for _, questId in ipairs(gates.questsNotDone or {}) do
    if questCompleted(snapshot, questId) then
      return false
    end
  end
  return true
end
Core.gatesMet = gatesMet

--- Held count: bags plus the bank as cached on the last bank visit.
local function heldCount(snapshot, itemId)
  return ((snapshot.items or {})[itemId] or 0) + ((snapshot.bank or {})[itemId] or 0)
end

-- The Sources the character can use: drops, neutral NPCs and NPCs of the
-- character's faction.
local function sourcesFor(req, snapshot)
  local result = {}
  for _, source in ipairs(req.sources or {}) do
    if source.faction == nil or source.faction == "Neutral" or source.faction == snapshot.faction then
      result[#result + 1] = source
    end
  end
  return result
end
Core.sourcesFor = sourcesFor

-- turnin is where an Active quest is handed in (req.turnIn, never in sources).
local NPC_SOURCE = { vendor = true, trainer = true, questgiver = true, turnin = true }

-- An NPC Source the player can walk to: vendor, trainer or quest giver.
-- Drops never count for Here, the banner or waypoints.
local function isNpcSource(source)
  return NPC_SOURCE[source.type] == true and source.zone ~= nil
end

-- A located Source: an NPC Source with coordinates, so it can get a
-- waypoint or a map marker.
local function isLocated(source)
  return isNpcSource(source) and source.x ~= nil and source.y ~= nil
end
Core.isLocated = isLocated

-- The Source a row's waypoint button points at: the first located Source,
-- preferring one in the character's zone.
local function waypointFor(sources, zone)
  local first
  for _, source in ipairs(sources) do
    if isLocated(source) then
      if source.zone == zone then
        return source
      end
      first = first or source
    end
  end
  return first
end
Core.waypointFor = waypointFor

local function hasVendorSource(sources)
  for _, source in ipairs(sources) do
    if source.type == "vendor" then
      return true
    end
  end
  return false
end

local function actionFor(req, sources)
  if req.kind == "item" then
    if hasVendorSource(sources) then
      return "Buy"
    end
    return "Get"
  elseif req.kind == "quest" then
    return "Pick up"
  elseif req.kind == "training" then
    return "Train"
  end
  return nil
end
Core.actionFor = actionFor

local function nameFor(req)
  if req.kind == "item" then
    return req.itemName
  elseif req.kind == "quest" then
    return req.questName
  elseif req.kind == "training" then
    return req.trainingName
  end
  return nil
end
Core.nameFor = nameFor

-- The quest a Requirement is about: the quest to pick up, or the quest an
-- item is turned in for. Returns the quest id (or nil) and whether that quest
-- is in the character's quest log now.
local function questFor(req, snapshot)
  local questId
  if req.kind == "quest" then
    questId = req.quest
  elseif req.kind == "item" and req.doneWhen and req.doneWhen.questTurnedIn then
    questId = req.doneWhen.questTurnedIn
  end
  if not questId then
    return nil, false
  end
  return questId, questAccepted(snapshot, questId)
end
Core.questFor = questFor

-- How many later quests of a chain follow each quest pickup in a Goal: the
-- Goal's quest Requirements reachable through questsDone gates, each counted
-- once. Returns { [questId] = n } with only the quests that have followers.
local function chainCounts(goal)
  local next = {}
  for _, req in ipairs(goal.requirements or {}) do
    if req.kind == "quest" then
      for _, before in ipairs((req.gates or {}).questsDone or {}) do
        next[before] = next[before] or {}
        table.insert(next[before], req.quest)
      end
    end
  end
  local counts = {}
  for before in pairs(next) do
    local seen, stack, n = { [before] = true }, { before }, 0
    while #stack > 0 do
      local quest = table.remove(stack)
      for _, after in ipairs(next[quest] or {}) do
        if not seen[after] then
          seen[after] = true
          n = n + 1
          stack[#stack + 1] = after
        end
      end
    end
    counts[before] = n
  end
  return counts
end
Core.chainCounts = chainCounts

--- Where an Active quest is handed in: "Turn in: NPC, Zone", "Turn in: NPC
--- (inside X)", or "Turn in: see your quest log" when the data doesn't say.
function Core.turnInText(turnIn)
  if not turnIn or not turnIn.npc then
    return "Turn in: see your quest log"
  end
  if turnIn.zone then
    return "Turn in: " .. turnIn.npc .. ", " .. turnIn.zone
  end
  return "Turn in: " .. turnIn.npc .. (turnIn.note and (" (" .. turnIn.note .. ")") or "")
end

--- " +3 quests" for a row that starts a chain, else "".
function Core.chainText(row)
  local n = row.chainAfter
  if not n or n == 0 then
    return ""
  end
  return " +" .. n .. (n == 1 and " quest" or " quests")
end

local TRACKED, SNOOZED, UNTRACKED = "Tracked", "Snoozed", "Untracked"
Core.TRACKED, Core.SNOOZED, Core.UNTRACKED = TRACKED, SNOOZED, UNTRACKED

Core.GROUPS = { "Professions", "Class", "Dungeons", "Riding", "Weapon skills" }

local function isSuggested(goal, snapshot, plan)
  local when = goal.suggestWhen
  if not when then
    return true
  end
  if when.class and not oneOf(snapshot.class, when.class) then
    return false
  end
  if when.race and not oneOf(snapshot.race, when.race) then
    return false
  end
  if when.faction and snapshot.faction ~= when.faction then
    return false
  end
  if when.profession and not skillLine(snapshot, when.profession) and not plannedOnly(snapshot, plan, when.profession) then
    return false
  end
  return true
end

-- Whether a Goal is there for a Planned profession the character hasn't
-- learned.
local function isPlannedGoal(goal, snapshot, plan)
  local profession = goal.suggestWhen and goal.suggestWhen.profession
  return profession ~= nil and plannedOnly(snapshot, plan, profession)
end

-- A Goal's Plan entry: its status, whether it is suggested, whether the
-- player set it, and whether it is Tracked right now (a Snoozed Goal is
-- Tracked from its level on).
local function planEntry(goal, snapshot, plan)
  local suggested = isSuggested(goal, snapshot, plan)
  local set = ((plan or {}).goals or {})[goal.id]
  local status, level
  if set then
    status, level = set.status, set.level
  else
    status = suggested and TRACKED or UNTRACKED
  end
  local tracked = status == TRACKED or (status == SNOOZED and (snapshot.level or 0) >= (level or 0))
  local suggestedStatus = suggested and TRACKED or UNTRACKED
  return {
    id = goal.id,
    name = goal.name,
    group = goal.group,
    status = status,
    snoozeLevel = status == SNOOZED and level or nil,
    suggested = suggested,
    set = set ~= nil,
    changed = set ~= nil and status ~= suggestedStatus,
    tracked = tracked,
    planned = isPlannedGoal(goal, snapshot, plan),
  }
end
Core.planEntry = planEntry

-- Tracked Goals in data order.
local function trackedGoals(data, snapshot, plan)
  local result = {}
  for _, goal in ipairs(data.goals or {}) do
    if planEntry(goal, snapshot, plan).tracked then
      result[#result + 1] = goal
    end
  end
  return result
end

-- Evaluates every Requirement of every Tracked Goal, filling held items in a
-- stable order (Goal order, then Requirement order) so the Needed/Held split
-- is deterministic when the held count is short. A Requirement whose gates are
-- not met gets gated = true and takes no held items; a Goal is still only
-- reached when all its Requirements, gated ones included, are Done.
local function evaluate(data, snapshot, plan)
  local remaining = {}
  local goals = {}
  for _, goal in ipairs(trackedGoals(data, snapshot, plan)) do
    local rows = {}
    local reached = true
    local chain = chainCounts(goal)
    for _, req in ipairs(goal.requirements or {}) do
      local sources = sourcesFor(req, snapshot)
      local row = {
        requirementId = req.id,
        goalId = goal.id,
        goalName = goal.name,
        kind = req.kind,
        action = actionFor(req, sources),
        name = nameFor(req),
        item = req.item,
        itemName = req.itemName,
        quest = req.quest,
        quantity = req.quantity,
        purpose = req.purpose,
        sources = sources,
        waypoint = waypointFor(sources, snapshot.zone),
      }
      row.logQuest, row.inLog = questFor(req, snapshot)
      row.chainAfter = req.kind == "quest" and chain[req.quest] or nil
      if isDone(req, snapshot, plan) then
        row.phase = DONE
      else
        reached = false
        local active = req.kind == "quest" and questAccepted(snapshot, req.quest)
        -- An accepted quest has met its gates, whatever they say now.
        row.gated = not active and not gatesMet(req, snapshot, plan)
        local gate = req.gates and req.gates.profession
        row.planned = isPlannedGoal(goal, snapshot, plan) or (gate ~= nil and plannedOnly(snapshot, plan, gate.name))
        if active then
          row.phase = ACTIVE
          row.action = "Active"
          -- The giver is behind us: point at where it is turned in instead.
          row.turnIn = req.turnIn
          row.waypoint = req.turnIn and isLocated(req.turnIn) and req.turnIn or nil
        elseif row.gated then
          row.phase = NEEDED
        elseif req.kind == "item" then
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
--- that are not Done (Needed or Held) and whose gates are met, in Plan order.
--- A Goal with nothing to show is left out.
function Core.tracker(data, snapshot, plan)
  local result = {}
  for _, goal in ipairs(evaluate(data, snapshot, plan)) do
    if not goal.reached then
      local rows = {}
      for _, row in ipairs(goal.requirements) do
        if row.phase ~= DONE and not row.gated then
          rows[#rows + 1] = row
        end
      end
      if #rows > 0 then
        result[#result + 1] = { id = goal.id, name = goal.name, group = goal.group, requirements = rows }
      end
    end
  end
  return result
end

local function hasSourceIn(row, zone)
  for _, source in ipairs(row.sources) do
    if isNpcSource(source) and source.zone == zone then
      return true
    end
  end
  return false
end

--- Here: the Needed Requirements in Tracked Goals, gates met, that have a
--- vendor, trainer or quest giver Source in the zone (drops never count).
--- Tracker-shaped: Goals in Plan order, each with its Here rows; Goals with
--- none are left out. zone defaults to the snapshot's zone.
function Core.here(data, snapshot, plan, zone)
  zone = zone or snapshot.zone
  local result = {}
  for _, goal in ipairs(evaluate(data, snapshot, plan)) do
    local rows = {}
    for _, row in ipairs(goal.requirements) do
      if row.phase == NEEDED and not row.gated and hasSourceIn(row, zone) then
        rows[#rows + 1] = row
      end
    end
    if #rows > 0 then
      result[#result + 1] = { id = goal.id, name = goal.name, group = goal.group, requirements = rows }
    end
  end
  return result
end

--- The zone banner: { zone, count } when Here is not empty and the banner
--- hasn't been shown for this zone this session, else nil. shown is the
--- game layer's in-memory set of zones already bannered this session.
function Core.banner(data, snapshot, plan, zone, shown)
  zone = zone or snapshot.zone
  if not zone or (shown or {})[zone] then
    return nil
  end
  local count = 0
  for _, goal in ipairs(Core.here(data, snapshot, plan, zone)) do
    count = count + #goal.requirements
  end
  if count == 0 then
    return nil
  end
  return { zone = zone, count = count }
end

local MARKER_SOURCE = { vendor = true, trainer = true }

--- Map markers: one per located vendor or trainer Source of the Needed
--- Requirements in Tracked Goals (gates met), across every zone. Requirements
--- on the same Source (zone, NPC and coordinates) share one marker.
--- Returns { { zone, x, y, npc, npcId, requirements = { { id, name,
--- goalName, quantity, action } } } } in Plan order.
function Core.mapMarkers(data, snapshot, plan)
  local markers, byKey = {}, {}
  for _, goal in ipairs(evaluate(data, snapshot, plan)) do
    for _, row in ipairs(goal.requirements) do
      if row.phase == NEEDED and not row.gated then
        for _, source in ipairs(row.sources) do
          if MARKER_SOURCE[source.type] and isLocated(source) then
            local key = table.concat({ source.zone, tostring(source.npcId or source.npc), source.x, source.y }, "|")
            local marker = byKey[key]
            if not marker then
              marker = { zone = source.zone, x = source.x, y = source.y, npc = source.npc, npcId = source.npcId, requirements = {} }
              byKey[key] = marker
              markers[#markers + 1] = marker
            end
            marker.requirements[#marker.requirements + 1] = {
              id = row.requirementId,
              name = row.name,
              goalName = row.goalName,
              quantity = row.quantity,
              action = row.action,
            }
          end
        end
      end
    end
  end
  return markers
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
  for _, goal in ipairs(trackedGoals(data, snapshot, plan)) do
    for _, req in ipairs(goal.requirements or {}) do
      if req.kind == "item" and not isDone(req, snapshot, plan) and gatesMet(req, snapshot, plan) then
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

--- The effective Plan: every Goal in the data, in data order, with
--- { id, name, group, status, snoozeLevel, suggested, set, changed, tracked }.
--- changed is true when the player set a status other than the suggestion's.
function Core.plan(data, snapshot, plan)
  local result = {}
  for _, goal in ipairs(data.goals or {}) do
    result[#result + 1] = planEntry(goal, snapshot, plan)
  end
  return result
end

local function copyPlan(plan)
  local new = {}
  for k, v in pairs(plan or {}) do
    new[k] = v
  end
  new.goals = {}
  for id, v in pairs((plan or {}).goals or {}) do
    new.goals[id] = v
  end
  return new
end

--- Sets a Goal's status. level is required for Snoozed (the level it wakes
--- at). Returns the new Plan state; the one passed in is not changed.
function Core.setGoalStatus(plan, goalId, status, level)
  assert(status == TRACKED or status == SNOOZED or status == UNTRACKED, "unknown Goal status")
  assert(status ~= SNOOZED or type(level) == "number", "Snoozed needs a level")
  local new = copyPlan(plan)
  new.goals[goalId] = { status = status, level = status == SNOOZED and level or nil }
  return new
end

--- Clears every Goal the player set, so all Goals follow the suggestion
--- again. Marked-done Requirements are kept. Returns the new Plan state.
function Core.resetToSuggested(plan)
  local new = copyPlan(plan)
  new.goals = {}
  return new
end

local function withPlanned(plan, name, value)
  local new = copyPlan(plan)
  new.planned = {}
  for k, v in pairs((plan or {}).planned or {}) do
    new.planned[k] = v
  end
  new.planned[name] = value
  return new
end

--- Adds a Planned profession. Returns the new Plan state.
function Core.addPlannedProfession(plan, name)
  return withPlanned(plan, name, true)
end

--- Removes a Planned profession. Returns the new Plan state.
function Core.removePlannedProfession(plan, name)
  return withPlanned(plan, name, nil)
end

--- Every profession the data has Goals for, in first-seen order, with
--- { name, learned, planned } for the Plan editor.
function Core.professions(data, snapshot, plan)
  local result, seen = {}, {}
  for _, goal in ipairs(data.goals or {}) do
    local name = goal.suggestWhen and goal.suggestWhen.profession
    if name and not seen[name] then
      seen[name] = true
      result[#result + 1] = {
        name = name,
        learned = skillLine(snapshot, name) ~= nil,
        planned = ((plan or {}).planned or {})[name] == true,
      }
    end
  end
  return result
end

--- Marks a Requirement done by hand. Returns the new Plan state; the one
--- passed in is not changed.
function Core.markDone(plan, requirementId)
  local new = {}
  for k, v in pairs(plan or {}) do
    new[k] = v
  end
  new.markedDone = {}
  for id, v in pairs((plan or {}).markedDone or {}) do
    new.markedDone[id] = v
  end
  new.markedDone[requirementId] = true
  return new
end

--- The item, quest and spell ids the game layer must put in the snapshot.
--- Returns { items = { [itemId] = true }, quests = { [questId] = true },
--- spells = { [spellId] = true } }.
function Core.watched(data)
  local items, quests, spells = {}, {}, {}
  for _, goal in ipairs(data.goals or {}) do
    for _, req in ipairs(goal.requirements or {}) do
      if req.kind == "item" then
        items[req.item] = true
      elseif req.kind == "quest" then
        quests[req.quest] = true
      end
      local when = req.doneWhen or {}
      if when.questTurnedIn then
        quests[when.questTurnedIn] = true
      end
      if when.spellKnown then
        spells[when.spellKnown] = true
      end
      local gates = req.gates or {}
      for _, questId in ipairs(gates.questsDone or {}) do
        quests[questId] = true
      end
      for _, questId in ipairs(gates.questsNotDone or {}) do
        quests[questId] = true
      end
    end
  end
  return { items = items, quests = quests, spells = spells }
end

ns.Core = Core
return Core
