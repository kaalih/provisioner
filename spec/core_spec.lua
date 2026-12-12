local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local CHEESE, EGG = 1001, 1002
local QUEST_A, QUEST_B = 501, 502
local SPELL = 7001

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

local function questReq(id, quest)
  return {
    id = id,
    kind = "quest",
    quest = quest,
    questName = "Quest " .. quest,
    purpose = "for " .. id,
    sources = { { type = "questgiver", zone = "Stormwind City" } },
  }
end

local function trainingReq(id, doneWhen)
  return {
    id = id,
    kind = "training",
    trainingName = "Training " .. id,
    purpose = "for " .. id,
    doneWhen = doneWhen,
    sources = { { type = "trainer", zone = "Stormwind City" } },
  }
end

local function gated(req, gates)
  req.gates = gates
  return req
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
      { items = { [CHEESE] = true, [EGG] = true }, quests = { [QUEST_A] = true, [QUEST_B] = true }, spells = {} },
      Core.watched(fixture())
    )
  end)

  it("also lists quest pickups, gate quests and spells to check", function()
    local data = onlyGoal("g", {
      questReq("pick", QUEST_A),
      trainingReq("spell", { spellKnown = SPELL }),
      gated(itemReq("gated", CHEESE, 1, QUEST_B), { questsDone = { 601 }, questsNotDone = { 602 } }),
    })
    assert.are.same({
      items = { [CHEESE] = true },
      quests = { [QUEST_A] = true, [QUEST_B] = true, [601] = true, [602] = true },
      spells = { [SPELL] = true },
    }, Core.watched(data))
  end)
end)

describe("quest pickup Requirement", function()
  local data = onlyGoal("g", { questReq("pick", QUEST_A) })

  it("is Needed while the quest is neither accepted nor completed", function()
    assert.are.same({ pick = "Needed" }, phases(data, snapshot()))
  end)

  it("is Active while the quest is in the log, and stays in the tracker", function()
    assert.are.same({ pick = "Active" }, phases(data, snapshot({ questLog = { [QUEST_A] = true } })))
    local row = Core.tracker(data, snapshot({ questLog = { [QUEST_A] = true } }), {})[1].requirements[1]
    assert.are.same({ "Active", "Active" }, { row.action, row.phase })
  end)

  it("is Active even when its gates no longer hold", function()
    local gated = onlyGoal("g", { questReq("pick", QUEST_A) })
    gated.goals[1].requirements[1].gates = { minLevel = 99 }
    assert.are.same({ pick = "Active" }, phases(gated, snapshot({ questLog = { [QUEST_A] = true } })))
  end)

  it("points an Active row at where the quest is turned in", function()
    local turnIn = { type = "turnin", zone = "Dun Morogh", npc = "Ragnar", x = 46.8, y = 52.4 }
    local withTurnIn = onlyGoal("g", { questReq("pick", QUEST_A) })
    withTurnIn.goals[1].requirements[1].turnIn = turnIn
    local row = Core.tracker(withTurnIn, snapshot({ questLog = { [QUEST_A] = true } }), {})[1].requirements[1]
    assert.equal(turnIn, row.turnIn)
    assert.equal(turnIn, row.waypoint)
    assert.equal("Turn in: Ragnar, Dun Morogh", Core.turnInText(row.turnIn))
    assert.equal("Turn in: Ragnar (inside BRD)", Core.turnInText({ npc = "Ragnar", note = "inside BRD" }))
    assert.equal("Turn in: see your quest log", Core.turnInText(nil))
  end)

  it("is not in Here once accepted", function()
    local here = Core.here(data, snapshot({ questLog = { [QUEST_A] = true } }), {})
    assert.are.same({}, here)
  end)

  it("is Done once the quest is completed", function()
    assert.are.same({ pick = "Done" }, phases(data, snapshot({ completedQuests = { [QUEST_A] = true } })))
  end)

  it("is never Held, whatever is in the bags", function()
    assert.are.same({ pick = "Needed" }, phases(data, snapshot({ items = { [QUEST_A] = 99 } })))
  end)

  it("shows as Pick up with the quest name", function()
    local row = Core.tracker(data, snapshot(), {})[1].requirements[1]
    assert.are.same({ "Pick up", "Quest " .. QUEST_A, "Needed" }, { row.action, row.name, row.phase })
  end)
end)

describe("training Requirement", function()
  it("is Needed until the spell is known, then Done", function()
    local data = onlyGoal("g", { trainingReq("t", { spellKnown = SPELL }) })
    assert.are.same({ t = "Needed" }, phases(data, snapshot()))
    assert.are.same({ t = "Done" }, phases(data, snapshot({ spells = { [SPELL] = true } })))
  end)

  it("is Done once the skill is known, for a weapon skill", function()
    local data = onlyGoal("g", { trainingReq("swords", { skill = "Swords" }) })
    assert.are.same({ swords = "Needed" }, phases(data, snapshot()))
    assert.are.same({ swords = "Done" }, phases(data, snapshot({ skills = { Swords = { rank = 1, max = 200 } } })))
  end)

  it("is Done once the rank is trained, judged by the skill's maximum", function()
    local data = onlyGoal("g", { trainingReq("expert", { skill = "Cooking", max = 225 }) })
    assert.are.same({ expert = "Needed" }, phases(data, snapshot({ skills = { Cooking = { rank = 150, max = 150 } } })))
    assert.are.same({ expert = "Done" }, phases(data, snapshot({ skills = { Cooking = { rank = 150, max = 225 } } })))
  end)

  it("is never Held", function()
    local data = onlyGoal("g", { trainingReq("t", { spellKnown = SPELL }) })
    assert.are.same({ t = "Needed" }, phases(data, snapshot({ items = { [SPELL] = 1 } })))
  end)

  it("shows as Train with the training name", function()
    local data = onlyGoal("g", { trainingReq("t", { spellKnown = SPELL }) })
    local row = Core.tracker(data, snapshot(), {})[1].requirements[1]
    assert.are.same({ "Train", "Training t", "Needed" }, { row.action, row.name, row.phase })
  end)
end)

describe("gates", function()
  local function visible(gates, fields)
    local data = onlyGoal("g", { gated(questReq("pick", QUEST_A), gates) })
    local tracker = Core.tracker(data, snapshot(fields), {})
    return #tracker == 1 and #tracker[1].requirements == 1
  end

  it("level: hidden below the level, shown at it", function()
    assert.is_false(visible({ minLevel = 41 }, { level = 40 }))
    assert.is_true(visible({ minLevel = 40 }, { level = 40 }))
  end)

  it("class: hidden for other classes, one class or a list", function()
    assert.is_false(visible({ class = "WARLOCK" }, { class = "WARRIOR" }))
    assert.is_true(visible({ class = "WARRIOR" }, { class = "WARRIOR" }))
    assert.is_true(visible({ class = { "MAGE", "WARRIOR" } }, { class = "WARRIOR" }))
    assert.is_false(visible({ class = { "MAGE", "PRIEST" } }, { class = "WARRIOR" }))
  end)

  it("race: hidden for other races, one race or a list", function()
    assert.is_false(visible({ race = "Dwarf" }, { race = "Human" }))
    assert.is_true(visible({ race = "Human" }, { race = "Human" }))
    assert.is_true(visible({ race = { "Dwarf", "Human" } }, { race = "Human" }))
    assert.is_false(visible({ race = { "Dwarf", "NightElf" } }, { race = "Human" }))
  end)

  it("race: hidden when the snapshot has no race", function()
    assert.is_false(visible({ race = "Human" }, {}))
  end)

  it("race: a gated item is left out of the Shopping list, Here and map markers", function()
    local req = gated(itemReq("totem", CHEESE, 1, QUEST_A), { race = "Orc" })
    req.sources[1].x, req.sources[1].y = 50, 50
    local data = onlyGoal("g", { req })
    local troll = snapshot({ race = "Troll" })
    assert.is_nil(Core.shoppingList(data, troll, {})[CHEESE])
    assert.are.same({}, Core.here(data, troll, {}))
    assert.are.same({}, Core.mapMarkers(data, troll, {}))
    local orc = snapshot({ race = "Orc" })
    assert.are.equal(1, Core.shoppingList(data, orc, {})[CHEESE].total)
    assert.are.equal(1, #Core.mapMarkers(data, orc, {}))
  end)

  it("faction: hidden for the other faction", function()
    assert.is_false(visible({ faction = "Horde" }, { faction = "Alliance" }))
    assert.is_true(visible({ faction = "Alliance" }, { faction = "Alliance" }))
  end)

  it("profession and skill: hidden without the profession or below the skill", function()
    local gate = { profession = { name = "Cooking", skill = 225 } }
    assert.is_false(visible(gate, {}))
    assert.is_false(visible(gate, { skills = { Cooking = { rank = 224, max = 300 } } }))
    assert.is_true(visible(gate, { skills = { Cooking = { rank = 225, max = 300 } } }))
  end)

  it("quests done: hidden until every listed quest is completed", function()
    local gate = { questsDone = { 601, 602 } }
    assert.is_false(visible(gate, { completedQuests = { [601] = true } }))
    assert.is_true(visible(gate, { completedQuests = { [601] = true, [602] = true } }))
  end)

  it("quests not done: hidden once any listed quest is completed", function()
    local gate = { questsNotDone = { 601, 602 } }
    assert.is_true(visible(gate, {}))
    assert.is_false(visible(gate, { completedQuests = { [602] = true } }))
  end)

  it("are all hard: one unmet gate hides the Requirement", function()
    assert.is_false(visible({ minLevel = 10, faction = "Horde" }, { level = 40, faction = "Alliance" }))
  end)

  it("a gated item counts toward neither the Shopping list nor the held split", function()
    local data = onlyGoal("g", {
      gated(itemReq("early", CHEESE, 10, QUEST_A), { minLevel = 50 }),
      itemReq("later", CHEESE, 10, QUEST_B),
    })
    local snap = snapshot({ items = { [CHEESE] = 10 } })
    assert.are.equal(10, Core.shoppingList(data, snap, {})[CHEESE].total)
    assert.are.same({ "later", "Held" }, {
      Core.tracker(data, snap, {})[1].requirements[1].requirementId,
      Core.tracker(data, snap, {})[1].requirements[1].phase,
    })
  end)

  it("leaves out a Goal whose remaining Requirements are all gated, without reaching it", function()
    local data = onlyGoal("g", { gated(questReq("pick", QUEST_A), { minLevel = 60 }) })
    assert.are.equal(0, #Core.tracker(data, snapshot(), {}))
    assert.is_false(Core.isGoalReached(data, snapshot(), {}, "g"))
  end)
end)

describe("mark done", function()
  it("makes any kind of Requirement Done", function()
    local data = onlyGoal("g", { questReq("pick", QUEST_A), trainingReq("t", { spellKnown = SPELL }) })
    local plan = Core.markDone(Core.markDone({}, "pick"), "t")
    assert.are.same({ pick = "Done", t = "Done" }, phases(data, snapshot(), plan))
  end)

  it("returns the new Plan state and leaves the old one as it was", function()
    local old = { markedDone = { a = true }, other = "kept" }
    local new = Core.markDone(old, "b")
    assert.are.same({ markedDone = { a = true, b = true }, other = "kept" }, new)
    assert.are.same({ a = true }, old.markedDone)
  end)
end)

describe("bank counts", function()
  local data = onlyGoal("g", { itemReq("cheese", CHEESE, 20, QUEST_A) })

  it("add the cached bank count to the bags for the held count", function()
    local snap = snapshot({ items = { [CHEESE] = 12 }, bank = { [CHEESE] = 8 } })
    assert.are.same({ cheese = "Held" }, phases(data, snap))
    assert.are.equal(20, Core.tracker(data, snap, {})[1].requirements[1].have)
  end)

  it("count toward the Shopping list's held number", function()
    local list = Core.shoppingList(data, snapshot({ items = { [CHEESE] = 2 }, bank = { [CHEESE] = 5 } }), {})
    assert.are.same({ 7, 13 }, { list[CHEESE].held, list[CHEESE].missing })
  end)

  it("work with only the bank holding the item", function()
    assert.are.same({ cheese = "Held" }, phases(data, snapshot({ bank = { [CHEESE] = 20 } })))
  end)
end)
