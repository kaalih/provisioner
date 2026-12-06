local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CoreVendor.lua").Core

local CHEESE, EGG, BREAD = 1001, 1002, 1003
local QUEST_A, QUEST_B = 501, 502

local ELAINE = { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine Trias", npcId = 483 }

local function itemReq(id, item, quantity, quest, sources)
  return {
    id = id,
    kind = "item",
    item = item,
    itemName = "Item " .. item,
    quantity = quantity,
    purpose = "for " .. id,
    doneWhen = { questTurnedIn = quest },
    sources = sources or { ELAINE },
  }
end

local function fixture()
  return {
    goals = {
      { id = "goal-a", name = "Goal A", group = "Professions", requirements = { itemReq("a-cheese", CHEESE, 20, QUEST_A) } },
      {
        id = "goal-b",
        name = "Goal B",
        group = "Class",
        requirements = { itemReq("b-cheese", CHEESE, 10, QUEST_B), itemReq("b-egg", EGG, 5, QUEST_B) },
      },
    },
  }
end

local function character(fields)
  local s = { class = "MAGE", faction = "Alliance", level = 40, zone = "Stormwind City", completedQuests = {}, questLog = {}, items = {}, bank = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function vendor(items, fields)
  local v = { zone = "Stormwind City", npcId = 483, npcName = "Elaine Trias", items = items }
  for k, val in pairs(fields or {}) do
    v[k] = val
  end
  return v
end

local function sells(index, item, stack, available, maxPerCall)
  return { index = index, item = item, name = "Item " .. item, stack = stack or 1, available = available or -1, maxPerCall = maxPerCall or 20 }
end

describe("vendor matches", function()
  it("matches a Needed item and buys the Shopping list total minus the held count", function()
    local data = { goals = { fixture().goals[1] } }
    local matches = Core.vendorMatches(data, character({ items = { [CHEESE] = 4 } }), {}, vendor({ sells(1, BREAD), sells(2, CHEESE) }))
    assert.are.equal(1, #matches)
    local m = matches[1]
    assert.are.equal(2, m.index)
    assert.are.equal(CHEESE, m.item)
    assert.are.equal(20, m.need)
    assert.are.equal(4, m.have)
    assert.are.equal(16, m.missing)
    assert.are.equal(16, m.buy)
    assert.are.same({ 16 }, m.calls)
    assert.is_false(m.short)
    assert.are.same({ "Goal A" }, m.goals)
  end)

  it("adds quantities across Goals and counts the bank", function()
    local m = Core.vendorMatches(fixture(), character({ items = { [CHEESE] = 3 }, bank = { [CHEESE] = 2 } }), {}, vendor({ sells(1, CHEESE, 1, -1, 200) }))[1]
    assert.are.equal(30, m.need)
    assert.are.equal(5, m.have)
    assert.are.equal(25, m.buy)
    assert.are.same({ "Goal A", "Goal B" }, m.goals)
    assert.are.same({ "for a-cheese", "for b-cheese" }, m.purposes)
  end)

  it("is no match when the held count covers the Shopping list", function()
    local matches = Core.vendorMatches(fixture(), character({ items = { [CHEESE] = 30, [EGG] = 9 } }), {}, vendor({ sells(1, CHEESE), sells(2, EGG) }))
    assert.are.same({}, matches)
  end)

  it("never buys for Done Requirements or Untracked Goals", function()
    local snapshot = character({ completedQuests = { [QUEST_A] = true } })
    local plan = Core.setGoalStatus({}, "goal-b", Core.UNTRACKED)
    assert.are.same({}, Core.vendorMatches(fixture(), snapshot, plan, vendor({ sells(1, CHEESE), sells(2, EGG) })))
  end)

  it("lists matches in vendor order", function()
    local matches = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(4, EGG), sells(7, CHEESE) }))
    assert.are.equal(EGG, matches[1].item)
    assert.are.equal(CHEESE, matches[2].item)
  end)

  it("splits the buy into calls of at most the vendor's per-call maximum", function()
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE, 1, -1, 20) }))[1]
    assert.are.equal(30, m.buy)
    assert.are.same({ 20, 10 }, m.calls)
  end)

  it("rounds up to whole purchases of the vendor's stack size", function()
    -- 5 eggs missing, sold 4 per purchase: two purchases, 8 eggs.
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, EGG, 4, -1, 20) }))[1]
    assert.are.equal(5, m.missing)
    assert.are.equal(8, m.buy)
    assert.are.same({ 8 }, m.calls)
    assert.are.equal(4, m.stack)
  end)

  it("gives the stack size as at least 1", function()
    local item = sells(1, CHEESE)
    item.stack = nil
    assert.are.equal(1, Core.vendorMatches(fixture(), character(), {}, vendor({ item }))[1].stack)
  end)

  it("keeps each call a whole number of purchases", function()
    -- 30 missing, 4 per purchase, at most 10 per call: 8 purchases of 4, 2 per call.
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE, 4, -1, 10) }))[1]
    assert.are.equal(32, m.buy)
    assert.are.same({ 8, 8, 8, 8 }, m.calls)
  end)

  it("buys what a limited-stock vendor has and stops", function()
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE, 1, 6) }))[1]
    assert.are.equal(30, m.missing)
    assert.are.equal(6, m.buy)
    assert.are.same({ 6 }, m.calls)
    assert.is_true(m.short)
  end)

  it("still shows a sold-out match, with nothing to buy", function()
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE, 1, 0) }))[1]
    assert.are.equal(30, m.missing)
    assert.are.equal(0, m.buy)
    assert.are.same({}, m.calls)
    assert.is_true(m.short)
  end)

  it("marks a match listed when a Source names this vendor by NPC id", function()
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE) }, { npcName = "Someone Else" }))[1]
    assert.is_true(m.listed)
  end)

  it("falls back to NPC name plus zone when the NPC id can't be read", function()
    local byName = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE) }, { npcId = false }))[1]
    assert.is_true(byName.listed)
    local otherZone = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE) }, { npcId = false, zone = "Ironforge" }))[1]
    assert.is_false(otherZone.listed)
  end)

  it("still matches an item at a vendor no Source names", function()
    local m = Core.vendorMatches(fixture(), character(), {}, vendor({ sells(1, CHEESE) }, { npcId = 999, npcName = "Other" }))[1]
    assert.are.equal(30, m.buy)
    assert.is_false(m.listed)
  end)

  it("ignores Sources of the other faction when deciding listed", function()
    local m = Core.vendorMatches(fixture(), character({ faction = "Horde" }), {}, vendor({ sells(1, CHEESE) }))[1]
    assert.is_false(m.listed)
  end)
end)

describe("buy amount", function()
  it("is never below zero", function()
    local buy, calls = Core.buyAmount(-4, 1, -1, 20)
    assert.are.equal(0, buy)
    assert.are.same({}, calls)
    assert.are.equal(0, (Core.buyAmount(0, 5, -1, 20)))
  end)

  it("treats a missing stack size and per-call maximum as one item and no limit", function()
    local buy, calls = Core.buyAmount(45, nil, nil, nil)
    assert.are.equal(45, buy)
    assert.are.same({ 45 }, calls)
  end)

  it("makes one purchase per call when the stack is bigger than the per-call maximum", function()
    local buy, calls = Core.buyAmount(7, 5, -1, 3)
    assert.are.equal(10, buy)
    assert.are.same({ 5, 5 }, calls)
  end)
end)
