-- Core: the Here widget's lines. Turns Here (Core.here) into the flat list of
-- Goal headers and objective lines the on-screen widget draws, styled like
-- the quest objective tracker. Pure Lua, no WoW API.

local _, ns = ...
local Core = ns.Core

-- The NPC to name under an objective: the first vendor, trainer or quest
-- giver Source in the zone.
local function sourceHere(sources, zone)
  for _, source in ipairs(sources) do
    if source.type ~= "drop" and source.zone == zone then
      return source
    end
  end
  return nil
end

local function objective(row)
  local text
  if row.kind == "item" then
    text = (row.action or "Get") .. " " .. (row.have or 0) .. "/" .. (row.quantity or 0) .. " " .. (row.name or "?")
  else
    text = (row.action or "Do") .. " " .. (row.name or "?")
  end
  if row.planned then
    text = text .. " (planned)"
  end
  return text
end

--- The Here widget for a zone (default: the snapshot's zone). collapsed maps
--- Goal ids to true for collapsed Goals. Returns { zone, count, lines }, where
--- count is the number of Requirements in Here and lines is, in Plan order,
--- { type = "goal", goalId, text, count, collapsed } for each Goal followed
--- (unless collapsed) by { type = "objective", goalId, requirementId, text,
--- detail, pin } for each of its Here Requirements, then one with ahead =
--- true and tooltip (the quest's objective text) for each of its Ahead rows
--- in the zone ("Collect 0/3 Roc Gizzard from Roc for <quest>", see
--- CoreAhead.lua). pin is the located Source for a waypoint (the one in this
--- zone first; for an Ahead row, the quest's giver), or nil.
function Core.hereWidget(data, snapshot, plan, collapsed, zone)
  zone = zone or snapshot.zone
  collapsed = collapsed or {}
  local lines, count = {}, 0
  for _, goal in ipairs(Core.here(data, snapshot, plan, zone)) do
    local isCollapsed = collapsed[goal.id] == true
    local ahead = goal.ahead or {}
    lines[#lines + 1] = {
      type = "goal",
      goalId = goal.id,
      text = goal.name,
      count = #goal.requirements + #ahead,
      collapsed = isCollapsed,
    }
    count = count + #goal.requirements + #ahead
    if not isCollapsed then
      for _, row in ipairs(goal.requirements) do
        local source = sourceHere(row.sources, zone)
        lines[#lines + 1] = {
          type = "objective",
          goalId = goal.id,
          requirementId = row.requirementId,
          text = objective(row),
          detail = source and source.npc or nil,
          pin = row.waypoint,
        }
      end
      for _, row in ipairs(ahead) do
        lines[#lines + 1] = {
          type = "objective",
          ahead = true,
          goalId = goal.id,
          requirementId = row.requirementId,
          text = Core.aheadText(row, zone),
          detail = Core.aheadDetail(row),
          tooltip = row.objectiveText,
          pin = row.waypoint,
        }
      end
    end
  end
  return { zone = zone, count = count, lines = lines }
end
