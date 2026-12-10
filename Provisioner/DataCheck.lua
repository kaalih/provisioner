-- Data check: pure Lua, no WoW API. Rejects malformed curated data so it
-- can't ship. Runs in CI over the real data (spec/data_spec.lua) and on load,
-- where it prints the problems instead of failing.

local _, ns = ...
ns = ns or {}

local DataCheck = {}

local KINDS = { item = true, quest = true, training = true }
local NPC_SOURCES = { vendor = true, trainer = true, questgiver = true }
local FACTIONS = { Alliance = true, Horde = true, Neutral = true }
local GROUPS = {
  Professions = true,
  Class = true,
  Dungeons = true,
  Riding = true,
  ["Weapon skills"] = true,
}

local function isId(v)
  return type(v) == "number" and v > 0 and v == math.floor(v)
end

local function isText(v)
  return type(v) == "string" and v ~= ""
end

-- A race or class value: one non-empty string or a non-empty list of them.
local function isOneOrList(v)
  if isText(v) then
    return true
  end
  if type(v) ~= "table" or #v == 0 then
    return false
  end
  for _, item in ipairs(v) do
    if not isText(item) then
      return false
    end
  end
  return true
end

-- A quest objective: an item to collect or a creature to kill, with the
-- zones where to do it (see CoreAhead.lua).
local function checkObjective(o, where, problems)
  if o.type == "item" then
    if not (isId(o.item) and isText(o.itemName)) then
      problems[#problems + 1] = where .. ": item objective needs item and itemName"
    end
  elseif o.type == "kill" then
    if not (isId(o.npc) and isText(o.npcName)) then
      problems[#problems + 1] = where .. ": kill objective needs npc and npcName"
    end
  else
    problems[#problems + 1] = where .. ": unknown objective type " .. tostring(o.type)
  end
  if o.count ~= nil and not isId(o.count) then
    problems[#problems + 1] = where .. ": objective count must be a whole number"
  end
  if type(o.where) ~= "table" or #o.where == 0 then
    problems[#problems + 1] = where .. ": objective has no zones (where)"
  else
    for _, w in ipairs(o.where) do
      if not isText(w.zone) then
        problems[#problems + 1] = where .. ": objective zone has no name"
      end
    end
  end
end

local function checkSource(source, where, problems)
  if NPC_SOURCES[source.type] then
    if not isText(source.zone) then
      problems[#problems + 1] = where .. ": " .. source.type .. " Source has no zone"
    end
    if not FACTIONS[source.faction] then
      problems[#problems + 1] = where .. ": " .. source.type .. " Source needs faction Alliance, Horde or Neutral"
    end
    if (source.x ~= nil) ~= (source.y ~= nil) then
      problems[#problems + 1] = where .. ": Source has only one of x and y"
    end
    for _, c in ipairs({ source.x, source.y }) do
      if type(c) ~= "number" or c < 0 or c > 100 then
        if c ~= nil then
          problems[#problems + 1] = where .. ": Source coordinates must be numbers from 0 to 100"
        end
      end
    end
  elseif source.type == "drop" then
    if not isText(source.note) then
      problems[#problems + 1] = where .. ": drop Source has no note"
    end
  else
    problems[#problems + 1] = where .. ": unknown Source type " .. tostring(source.type)
  end
end

local function checkRequirement(req, where, problems)
  if not KINDS[req.kind] then
    problems[#problems + 1] = where .. ": unknown Requirement kind " .. tostring(req.kind)
  elseif req.kind == "item" then
    if not isId(req.item) then
      problems[#problems + 1] = where .. ": item Requirement has no item id"
    end
    if not isText(req.itemName) then
      problems[#problems + 1] = where .. ": item Requirement has no itemName"
    end
    if not isId(req.quantity) then
      problems[#problems + 1] = where .. ": item Requirement has no quantity"
    end
    if not (req.doneWhen and isId(req.doneWhen.questTurnedIn)) then
      problems[#problems + 1] = where .. ": item Requirement has no Done condition (doneWhen.questTurnedIn)"
    end
  elseif req.kind == "quest" then
    if not isId(req.quest) then
      problems[#problems + 1] = where .. ": quest Requirement has no quest id"
    end
    if not isText(req.questName) then
      problems[#problems + 1] = where .. ": quest Requirement has no questName"
    end
    for _, o in ipairs(req.objectives or {}) do
      checkObjective(o, where, problems)
    end
  elseif req.kind == "training" then
    if not isText(req.trainingName) then
      problems[#problems + 1] = where .. ": training Requirement has no trainingName"
    end
    local when = req.doneWhen or {}
    if not (isId(when.spellKnown) or isText(when.skill)) then
      problems[#problems + 1] = where .. ": training Requirement has no Done condition (spellKnown or skill)"
    end
  end
  if not isText(req.purpose) then
    problems[#problems + 1] = where .. ": Requirement has no purpose"
  end
  if type(req.sources) ~= "table" or #req.sources == 0 then
    problems[#problems + 1] = where .. ": Requirement has no Sources"
  else
    for i, source in ipairs(req.sources) do
      checkSource(source, where .. " Source " .. i, problems)
    end
  end
  local gates = req.gates
  if gates and gates.faction and not FACTIONS[gates.faction] then
    problems[#problems + 1] = where .. ": unknown faction gate " .. tostring(gates.faction)
  end
  if gates and gates.race ~= nil and not isOneOrList(gates.race) then
    problems[#problems + 1] = where .. ": race gate must be a race token or a list of them"
  end
end

local function checkGoal(goal, where, problems, seen)
  if not isText(goal.id) then
    problems[#problems + 1] = where .. ": Goal has no id"
  elseif seen.goals[goal.id] then
    problems[#problems + 1] = where .. ": duplicate Goal id " .. goal.id
  end
  seen.goals[goal.id or where] = true
  where = (goal.id and ("Goal " .. goal.id)) or where
  if not isText(goal.name) then
    problems[#problems + 1] = where .. ": Goal has no name"
  end
  if not GROUPS[goal.group] then
    problems[#problems + 1] = where .. ": unknown group " .. tostring(goal.group)
  end
  local when = goal.suggestWhen or {}
  if goal.group == "Dungeons" and not FACTIONS[when.faction] then
    problems[#problems + 1] = where .. ": dungeon Goal needs suggestWhen.faction (Alliance, Horde or Neutral)"
  end
  if goal.group == "Class" and not when.class then
    problems[#problems + 1] = where .. ": class Goal needs suggestWhen.class"
  end
  if when.race ~= nil and not isOneOrList(when.race) then
    problems[#problems + 1] = where .. ": suggestWhen.race must be a race token or a list of them"
  end
  if goal.group == "Professions" and not isText(when.profession) then
    problems[#problems + 1] = where .. ": profession Goal needs suggestWhen.profession"
  end
  if type(goal.requirements) ~= "table" or #goal.requirements == 0 then
    problems[#problems + 1] = where .. ": Goal has no Requirements"
    return
  end
  for i, req in ipairs(goal.requirements) do
    local reqWhere = where .. " Requirement " .. (req.id or i)
    if not isText(req.id) then
      problems[#problems + 1] = reqWhere .. ": Requirement has no id"
    elseif seen.requirements[req.id] then
      problems[#problems + 1] = reqWhere .. ": duplicate Requirement id " .. req.id
    else
      seen.requirements[req.id] = true
    end
    checkRequirement(req, reqWhere, problems)
  end
end

--- Checks every data set. Returns a list of problems; empty means the data
--- is well formed.
function DataCheck.check(data)
  local problems = {}
  local seen = { goals = {}, requirements = {} }
  if type(data.sets) ~= "table" or #data.sets == 0 then
    problems[#problems + 1] = "no data sets"
    return problems
  end
  for i, set in ipairs(data.sets) do
    local where = "set " .. (set.name or i)
    if not isText(set.name) then
      problems[#problems + 1] = where .. ": data set has no name"
    end
    if not isText(set.clientVersion) then
      problems[#problems + 1] = where .. ": data set has no clientVersion stamp"
    end
    for j, goal in ipairs(set.goals or {}) do
      checkGoal(goal, where .. " Goal " .. j, problems, seen)
    end
  end
  return problems
end

ns.DataCheck = DataCheck
return DataCheck
