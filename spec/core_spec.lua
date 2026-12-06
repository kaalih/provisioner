local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local CHEESE, EGG = 1001, 1002
local QUEST_A, QUEST_B = 501, 502

local function itemReq(id, item, quantity, quest)
  return {
    id = id,
    kind = "item",
    item = item,
    itemName = "Item " .. item,
    quantity = quantity,
    purpose = "for " .. id,
    doneWhen = { questTurnedIn = quest },
    sources = { { type = "vendor", zone = "Stormwind City", npc = "Cheese Seller" } },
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

local function snapshot(fields)
  local s = { class = "WARRIOR", faction = "Alliance", level = 40, zone = "Stormwind City", completedQuests = {}, questLog = {}, items = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function phases(data, snap, plan)
  local result = {}
  for _, goal in ipairs(Core.goals(data, snap, plan or {})) do
    for _, row in ipairs(goal.requirements) do
      result[row.requirementId] = row.phase
    end
  end
  return result
end

local function onlyGoal(id, requirements)
  return { goals = { { id = id, name = id, requirements = requirements } } }
end

describe("item Requirement phase", function()
  local data = onlyGoal("g", { itemReq("cheese", CHEESE, 20, QUEST_A) })

  it("is Needed while the held count is below the quantity", function()
    assert.are.same({ cheese = "Needed" }, phases(data, snapshot({ items = { [CHEESE] = 19 } })))
  end)

  it("is Held once the held count covers the quantity", function()
    assert.are.same({ cheese = "Held" }, phases(data, snapshot({ items = { [CHEESE] = 20 } })))
  end)

  it("is Done once its quest is turned in, whatever is held", function()
    local snap = snapshot({ items = { [CHEESE] = 0 }, completedQuests = { [QUEST_A] = true } })
    assert.are.same({ cheese = "Done" }, phases(data, snap))
  end)

  it("stays Held, not Done, when the quest is only in the log", function()
    local snap = snapshot({ items = { [CHEESE] = 20 }, questLog = { [QUEST_A] = true } })
    assert.are.same({ cheese = "Held" }, phases(data, snap))
  end)

  it("is Done when the player marked it done", function()
    assert.are.same({ cheese = "Done" }, phases(data, snapshot(), { markedDone = { cheese = true } }))
  end)
end)

describe("Shopping list", function()
  it("adds the quantities of the same item across Goals", function()
    local list = Core.shoppingList(fixture(), snapshot({ items = { [CHEESE] = 4 } }), {})
    assert.are.same({ total = 30, held = 4, missing = 26 }, { total = list[CHEESE].total, held = list[CHEESE].held, missing = list[CHEESE].missing })
  end)

  it("leaves out Requirements that are Done", function()
    local list = Core.shoppingList(fixture(), snapshot({ items = { [CHEESE] = 4 }, completedQuests = { [QUEST_A] = true } }), {})
    assert.are.equal(10, list[CHEESE].total)
    assert.are.equal(6, list[CHEESE].missing)
  end)

  it("never goes below zero missing", function()
    local list = Core.shoppingList(fixture(), snapshot({ items = { [CHEESE] = 50, [EGG] = 5 } }), {})
    assert.are.equal(0, list[CHEESE].missing)
    assert.are.equal(0, list[EGG].missing)
  end)

  it("has no entry for an item whose Requirements are all Done", function()
    local list = Core.shoppingList(fixture(), snapshot({ completedQuests = { [QUEST_A] = true, [QUEST_B] = true } }), {})
    assert.is_nil(list[CHEESE])
    assert.is_nil(list[EGG])
  end)
end)

describe("Needed/Held split when the held count is short", function()
  it("fills Requirements in Goal order, then Requirement order", function()
    -- 25 cheese: goal-a's 20 are covered first, goal-b's 10 get the other 5.
    local result = phases(fixture(), snapshot({ items = { [CHEESE] = 25 } }))
    assert.are.equal("Held", result["a-cheese"])
    assert.are.equal("Needed", result["b-cheese"])
  end)

  it("gives a later Requirement the held items when an earlier one is Done", function()
    local result = phases(fixture(), snapshot({ items = { [CHEESE] = 10 }, completedQuests = { [QUEST_A] = true } }))
    assert.are.equal("Done", result["a-cheese"])
    assert.are.equal("Held", result["b-cheese"])
  end)

  it("reports how many held items each Requirement was given", function()
    local tracker = Core.tracker(fixture(), snapshot({ items = { [CHEESE] = 25 } }), {})
    assert.are.equal(20, tracker[1].requirements[1].have)
    assert.are.equal(5, tracker[2].requirements[1].have)
  end)
end)

describe("Goal reached", function()
  it("is not reached while any Requirement is not Done", function()
    local snap = snapshot({ items = { [CHEESE] = 30, [EGG] = 5 } })
    assert.is_false(Core.isGoalReached(fixture(), snap, {}, "goal-a"))
  end)

  it("is reached when all its Requirements are Done", function()
    local snap = snapshot({ completedQuests = { [QUEST_A] = true } })
    assert.is_true(Core.isGoalReached(fixture(), snap, {}, "goal-a"))
    assert.is_false(Core.isGoalReached(fixture(), snap, {}, "goal-b"))
  end)
end)

describe("tracker", function()
  it("groups rows by Goal in Plan order", function()
    local tracker = Core.tracker(fixture(), snapshot(), {})
    assert.are.same({ "goal-a", "goal-b" }, { tracker[1].id, tracker[2].id })
    assert.are.same({ "b-cheese", "b-egg" }, { tracker[2].requirements[1].requirementId, tracker[2].requirements[2].requirementId })
  end)

  it("shows a Needed item row as something to buy, with its Goal and Source", function()
    local row = Core.tracker(fixture(), snapshot({ items = { [CHEESE] = 3 } }), {})[1].requirements[1]
    assert.are.equal("Buy", row.action)
    assert.are.equal("Needed", row.phase)
    assert.are.equal(20, row.quantity)
    assert.are.equal(3, row.have)
    assert.are.equal("Goal A", row.goalName)
    assert.are.equal("Stormwind City", row.sources[1].zone)
  end)

  it("keeps Held rows", function()
    local row = Core.tracker(fixture(), snapshot({ items = { [CHEESE] = 20 } }), {})[1].requirements[1]
    assert.are.equal("Held", row.phase)
  end)

  it("drops a reached Goal", function()
    local tracker = Core.tracker(fixture(), snapshot({ completedQuests = { [QUEST_A] = true } }), {})
    assert.are.equal(1, #tracker)
    assert.are.equal("goal-b", tracker[1].id)
  end)

  it("drops Done rows from a Goal that is not reached", function()
    local data = onlyGoal("g", { itemReq("one", CHEESE, 1, QUEST_A), itemReq("two", EGG, 1, QUEST_B) })
    local tracker = Core.tracker(data, snapshot({ completedQuests = { [QUEST_A] = true } }), {})
    assert.are.equal(1, #tracker[1].requirements)
    assert.are.equal("two", tracker[1].requirements[1].requirementId)
  end)

  it("says Get for an item with only a drop Source", function()
    local req = itemReq("egg", EGG, 5, QUEST_A)
    req.sources = { { type = "drop", note = "Buzzards" } }
    local row = Core.tracker(onlyGoal("g", { req }), snapshot(), {})[1].requirements[1]
    assert.are.equal("Get", row.action)
  end)
end)

describe("watched ids", function()
  it("lists the items and Done quests the snapshot must cover", function()
    assert.are.same(
      { items = { [CHEESE] = true, [EGG] = true }, quests = { [QUEST_A] = true, [QUEST_B] = true } },
      Core.watched(fixture())
    )
  end)
end)
