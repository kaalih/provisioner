-- Provisioner core, trainer and quest giver questions: pure Lua 5.1, no WoW
-- API. Loaded after Core.lua and CoreVendor.lua and adds to ns.Core.
--
-- Trainer shape (built by the game layer from the open trainer):
--   { zone = "Stormwind City", npcId = 1430, npcName = "Tomas",
--     services = { ["Expert Cooking"] = true, ... } }  -- names it offers

local _, ns = ...
ns = ns or {}

local Core = ns.Core

local function neededRows(data, snapshot, plan, kind)
  local rows = {}
  for _, goal in ipairs(Core.tracker(data, snapshot, plan)) do
    for _, row in ipairs(goal.requirements) do
      if row.kind == kind and row.phase == Core.NEEDED then
        rows[#rows + 1] = row
      end
    end
  end
  return rows
end

local function offers(row, trainer)
  if (trainer.services or {})[row.name] then
    return true
  end
  for _, source in ipairs(row.sources) do
    if Core.sourceNamesNpc(source, "trainer", trainer) then
      return true
    end
  end
  return false
end

--- Lines for the training Requirements this trainer offers: Needed, in a
--- Tracked Goal, gates met, and either listed with this trainer as a Source
--- or among the services the trainer shows. Each line:
--- { requirementId, text = "You can learn Expert Cooking here", goalName,
---   purpose }. Empty for an unrelated trainer.
function Core.trainerLines(data, snapshot, plan, trainer)
  local lines = {}
  for _, row in ipairs(neededRows(data, snapshot, plan, "training")) do
    if offers(row, trainer) then
      lines[#lines + 1] = {
        requirementId = row.requirementId,
        text = "You can learn " .. (row.name or "?") .. " here",
        goalName = row.goalName,
        purpose = row.purpose,
      }
    end
  end
  return lines
end

--- The quest giver line for a quest: when the quest is a Needed quest pickup
--- Requirement in a Tracked Goal (gates met), { text, goals } where text is
--- the Requirement's purpose (e.g. "Leads to Deadmines") and goals names
--- every Goal it serves. nil for any other quest.
function Core.questLine(data, snapshot, plan, questId)
  local text, goals
  for _, row in ipairs(neededRows(data, snapshot, plan, "quest")) do
    if row.quest == questId then
      goals = goals or {}
      goals[#goals + 1] = row.goalName
      text = text or row.purpose or ("Needed for " .. row.goalName)
    end
  end
  if not text then
    return nil
  end
  return { text = text, goals = goals }
end

return Core
