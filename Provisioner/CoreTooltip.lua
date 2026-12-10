-- Provisioner core, item tooltips and the keep warning: pure Lua 5.1, no WoW
-- API. Adds questions to ns.Core (loaded after Core.lua).
--
-- An item counts when it is asked for by an item Requirement in a Tracked
-- Goal that is not Done (Needed or Held). Gated Requirements count too: the
-- player will need the item once the gate opens, so it should not be sold.
--
-- Tooltip lines are { text = "...", color = "green" | "yellow" | "red" }.
-- Core.TOOLTIP_COLORS maps each colour to r, g, b for the game layer.
--
--   One Requirement:   "Need 20, have 12"          (yellow, or green once held)
--                      "<Goal>: <purpose>"
--   Several:           "Needed for 3 Goals (hold Shift)"
--                      "Need 30, have 12"
--     with Shift:      "Needed for 3 Goals", then one line per Requirement
--                      "<Goal>: <quantity> for <purpose>", coloured by its Phase.
--   Keep warning (opts.keep, e.g. while a vendor is open): every line is red
--   and the first line starts with "Keep: ".

local _, ns = ...
ns = ns or {}
local Core = ns.Core or {}

Core.TOOLTIP_COLORS = {
  green = { 0.25, 1.0, 0.25 },
  yellow = { 1.0, 0.82, 0.0 },
  red = { 1.0, 0.25, 0.25 },
}

local function heldCount(snapshot, itemId)
  return ((snapshot.items or {})[itemId] or 0) + ((snapshot.bank or {})[itemId] or 0)
end

--- The item index: for every item that counts toward a Requirement that is
--- not Done in a Tracked Goal, its Requirements (in Plan order), the summed
--- quantity and the held count. Rebuild it when the Plan, the data or the
--- snapshot changes; a tooltip then looks up one item without scanning data.
--- The shape is internal to the core: pass it to Core.tooltipLines.
function Core.tooltipIndex(data, snapshot, plan)
  local index = {}
  for _, goal in ipairs(Core.goals(data, snapshot, plan or {})) do
    for _, row in ipairs(goal.requirements) do
      if row.kind == "item" and row.phase ~= Core.DONE then
        local entry = index[row.item]
        if not entry then
          entry = { rows = {}, total = 0, held = heldCount(snapshot, row.item), goals = 0, seenGoal = {} }
          index[row.item] = entry
        end
        entry.rows[#entry.rows + 1] = row
        entry.total = entry.total + (row.quantity or 0)
        if not entry.seenGoal[row.goalId] then
          entry.seenGoal[row.goalId] = true
          entry.goals = entry.goals + 1
        end
      end
    end
  end
  -- Ahead: items a quest objective asks for, before or while the quest is in
  -- the log (see CoreAhead.lua). They show and get the keep warning like an
  -- item Requirement, with the quest as their purpose.
  local ahead = Core.ahead and Core.ahead(data, snapshot, plan or {}, nil, true) or {}
  for _, goal in ipairs(data.goals or {}) do
    for _, later in ipairs(ahead[goal.id] or {}) do
      if later.type == "item" then
        local entry = index[later.item]
        if not entry then
          entry = { rows = {}, total = 0, held = heldCount(snapshot, later.item), goals = 0, seenGoal = {} }
          index[later.item] = entry
        end
        local stage = later.stage == Core.IN_LOG and "in your log" or (later.stage == Core.NEXT and "to pick up" or "later step")
        entry.rows[#entry.rows + 1] = {
          goalId = later.goalId,
          goalName = later.goalName,
          itemName = later.itemName,
          quantity = later.count or 1,
          purpose = later.questName .. " (" .. stage .. ")",
          phase = later.held and Core.HELD or Core.NEEDED,
        }
        entry.total = entry.total + (later.count or 1)
        if not entry.seenGoal[later.goalId] then
          entry.seenGoal[later.goalId] = true
          entry.goals = entry.goals + 1
        end
      end
    end
  end
  return index
end

local function countText(total, held)
  return "Need " .. total .. ", have " .. held
end

local function rowText(row)
  local text = row.goalName .. ": " .. (row.quantity or 0)
  if row.purpose then
    text = text .. " for " .. row.purpose
  end
  return text
end

local function keepPrefix(text, keep)
  if keep then
    return "Keep: " .. text
  end
  return text
end

--- The tooltip lines for one item from a prebuilt index. opts.shift lists
--- every Requirement; opts.keep turns the lines into the red keep warning.
--- Returns an empty list for an item that counts toward nothing.
function Core.tooltipLines(index, itemId, opts)
  opts = opts or {}
  local entry = index[itemId]
  if not entry then
    return {}
  end
  local covered = entry.held >= entry.total
  local color = opts.keep and "red" or (covered and "green" or "yellow")
  local lines = {}
  if #entry.rows == 1 then
    local row = entry.rows[1]
    lines[1] = { text = keepPrefix(countText(entry.total, entry.held), opts.keep), color = color }
    lines[2] = { text = row.goalName .. ": " .. (row.purpose or row.itemName or ""), color = color }
    return lines
  end
  local what = "Needed for " .. entry.goals .. (entry.goals == 1 and " Goal" or " Goals")
  if not opts.shift then
    lines[1] = { text = keepPrefix(what .. " (hold Shift)", opts.keep), color = color }
    lines[2] = { text = countText(entry.total, entry.held), color = color }
    return lines
  end
  lines[1] = { text = keepPrefix(what .. ", " .. countText(entry.total, entry.held):lower(), opts.keep), color = color }
  for _, row in ipairs(entry.rows) do
    local rowColor = "red"
    if not opts.keep then
      rowColor = row.phase == Core.HELD and "green" or "yellow"
    end
    lines[#lines + 1] = { text = rowText(row), color = rowColor }
  end
  return lines
end

--- The tooltip lines for one item: see Core.tooltipLines. Builds the index
--- on every call; the game layer keeps one index and calls tooltipLines.
function Core.tooltip(data, snapshot, plan, itemId, opts)
  return Core.tooltipLines(Core.tooltipIndex(data, snapshot, plan), itemId, opts)
end

--- Whether selling an item gets the keep warning: it counts toward a
--- Requirement in a Tracked Goal that is not Done (Needed or Held).
function Core.keepWarning(data, snapshot, plan, itemId)
  return Core.tooltipIndex(data, snapshot, plan)[itemId] ~= nil
end

--- Every item that gets the keep warning, as { [itemId] = true }: the items
--- the bag borders mark while a vendor is open.
function Core.keepItems(data, snapshot, plan)
  local items = {}
  for itemId in pairs(Core.tooltipIndex(data, snapshot, plan)) do
    items[itemId] = true
  end
  return items
end

ns.Core = Core
return Core
