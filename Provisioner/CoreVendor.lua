-- Provisioner core, vendor questions: pure Lua 5.1, no WoW API. Loaded after
-- Core.lua and adds to ns.Core.
--
-- Vendor shape (built by the game layer from the open merchant):
--   { zone = "Stormwind City",
--     npcId = 483,            -- from the GUID, nil when it can't be read
--     npcName = "Elaine Trias",
--     items = { { index = 3, item = 8932, name = "Alterac Swiss",
--                 stack = 1,       -- items per purchase (the vendor's batch size)
--                 available = -1,  -- purchases in stock; -1 or nil is unlimited
--                 maxPerCall = 20  -- most items one buy call may ask for
--               }, ... } }
--
-- The buy amount is the Shopping list total minus the held count, rounded up
-- to whole purchases of the vendor's stack size and capped at the stock. It is
-- split into buy calls of at most maxPerCall items, each a whole number of
-- purchases; every call's quantity counts items, not purchases.

local _, ns = ...
ns = ns or {}

local Core = ns.Core

-- Whether a Source of the given type names this NPC ({ zone, npcId,
-- npcName }): its NPC id when both sides have one, otherwise its NPC name in
-- the same zone. Shared with the trainer lines (CoreTrainer.lua).
function Core.sourceNamesNpc(source, sourceType, npc)
  if source.type ~= sourceType or source.zone ~= npc.zone then
    return false
  end
  if source.npcId and npc.npcId then
    return source.npcId == npc.npcId
  end
  return source.npc ~= nil and source.npc == npc.npcName
end

local function sourceIsVendor(source, vendor)
  return Core.sourceNamesNpc(source, "vendor", vendor)
end

-- Item counts per buy call: whole purchases, at most maxPerCall items each
-- (but always at least one purchase per call).
local function splitCalls(purchases, stack, maxPerCall)
  local perCall = math.max(1, math.floor((maxPerCall or math.huge) / stack))
  local calls = {}
  local left = purchases
  while left > 0 do
    local n = math.min(left, perCall)
    calls[#calls + 1] = n * stack
    left = left - n
  end
  return calls
end

--- How many of an item to buy: the missing count rounded up to whole
--- purchases of stack items, capped at available purchases (-1 or nil is
--- unlimited). Returns the item count bought, the buy calls (item counts) and
--- whether the stock fell short of what is missing.
function Core.buyAmount(missing, stack, available, maxPerCall)
  stack = math.max(1, stack or 1)
  if missing <= 0 then
    return 0, {}, false
  end
  local purchases = math.ceil(missing / stack)
  local short = false
  if available and available >= 0 and available < purchases then
    purchases = available
    short = true
  end
  if purchases <= 0 then
    return 0, {}, short
  end
  return purchases * stack, splitCalls(purchases, stack, maxPerCall), short
end

--- The vendor's items that match a Needed Requirement, in vendor order.
--- Each match: { index, item, itemName, need, have, missing, buy, calls,
--- stack, short, goals = { goal names }, purposes = { purpose texts },
--- listed }. stack is the vendor's items per purchase (at least 1).
--- need is the Shopping list total and have the held count; buy is what the
--- Buy button buys (0 when the vendor is sold out); listed is true when one
--- of the item's Sources names this vendor. An item with nothing missing is
--- not a match.
function Core.vendorMatches(data, snapshot, plan, vendor)
  local list = Core.shoppingList(data, snapshot, plan)
  local needed = {}
  for _, goal in ipairs(Core.tracker(data, snapshot, plan)) do
    for _, row in ipairs(goal.requirements) do
      if row.kind == "item" and row.phase == Core.NEEDED then
        local info = needed[row.item]
        if not info then
          info = { goals = {}, purposes = {}, listed = false, seenGoal = {} }
          needed[row.item] = info
        end
        if not info.seenGoal[row.goalId] then
          info.seenGoal[row.goalId] = true
          info.goals[#info.goals + 1] = row.goalName
        end
        info.purposes[#info.purposes + 1] = row.purpose
        for _, source in ipairs(row.sources) do
          if sourceIsVendor(source, vendor) then
            info.listed = true
          end
        end
      end
    end
  end

  local matches = {}
  for _, vendorItem in ipairs(vendor.items or {}) do
    local entry = list[vendorItem.item]
    local info = needed[vendorItem.item]
    if entry and info and entry.missing > 0 then
      local buy, calls, short = Core.buyAmount(entry.missing, vendorItem.stack, vendorItem.available, vendorItem.maxPerCall)
      matches[#matches + 1] = {
        index = vendorItem.index,
        item = vendorItem.item,
        itemName = entry.itemName or vendorItem.name,
        need = entry.total,
        have = entry.held,
        missing = entry.missing,
        buy = buy,
        calls = calls,
        stack = math.max(1, vendorItem.stack or 1),
        short = short,
        goals = info.goals,
        purposes = info.purposes,
        listed = info.listed,
      }
    end
  end
  return matches
end

return Core
