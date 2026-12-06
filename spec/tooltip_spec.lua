local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CoreTooltip.lua").Core

local CHEESE, EGG, ROCK = 1001, 1002, 1003
local QUEST_A, QUEST_B = 501, 502

local function itemReq(id, item, quantity, quest, purpose)
  return {
    id = id,
    kind = "item",
    item = item,
    itemName = "Item " .. item,
    quantity = quantity,
    purpose = purpose,
    doneWhen = { questTurnedIn = quest },
    sources = { { type = "vendor", zone = "Stormwind City", npc = "Cheese Seller" } },
  }
end

local function data()
  return {
    goals = {
      {
        id = "cooking-300",
        name = "Cooking 300",
        group = "Professions",
        requirements = { itemReq("a-cheese", CHEESE, 20, QUEST_A, "Clamlette Surprise (Tanaris)") },
      },
      {
        id = "egg-quest",
        name = "Egg quest",
        group = "Class",
        requirements = {
          itemReq("b-cheese", CHEESE, 10, QUEST_B, "Cheese for B"),
          itemReq("b-egg", EGG, 5, QUEST_B, "Eggs for B"),
        },
      },
    },
  }
end

local function snapshot(fields)
  local s = { class = "WARRIOR", faction = "Alliance", level = 40, completedQuests = {}, questLog = {}, items = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function texts(lines)
  local result = {}
  for i, line in ipairs(lines) do
    result[i] = line.text
  end
  return result
end

local function colors(lines)
  local result = {}
  for i, line in ipairs(lines) do
    result[i] = line.color
  end
  return result
end

describe("item tooltips", function()
  describe("an item for one Requirement", function()
    it("shows the count and the purpose in yellow while more is needed", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [EGG] = 2 } }), {}, EGG)
      assert.same({ "Need 5, have 2", "Egg quest: Eggs for B" }, texts(lines))
      assert.same({ "yellow", "yellow" }, colors(lines))
    end)

    it("turns green once the held count covers it, bank included", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [EGG] = 3 }, bank = { [EGG] = 2 } }), {}, EGG)
      assert.same({ "Need 5, have 5", "Egg quest: Eggs for B" }, texts(lines))
      assert.same({ "green", "green" }, colors(lines))
    end)

    it("is a red keep warning when asked, whether Needed or Held", function()
      local needed = Core.tooltip(data(), snapshot({ items = { [EGG] = 1 } }), {}, EGG, { keep = true })
      assert.same({ "Keep: Need 5, have 1", "Egg quest: Eggs for B" }, texts(needed))
      assert.same({ "red", "red" }, colors(needed))
      local held = Core.tooltip(data(), snapshot({ items = { [EGG] = 9 } }), {}, EGG, { keep = true })
      assert.same({ "red", "red" }, colors(held))
    end)

    it("counts only the Requirements left once another for the same item is Done", function()
      local lines = Core.tooltip(data(), snapshot({ completedQuests = { [QUEST_B] = true }, items = { [CHEESE] = 4 } }), {}, CHEESE)
      assert.same({ "Need 20, have 4", "Cooking 300: Clamlette Surprise (Tanaris)" }, texts(lines))
    end)
  end)

  describe("an item for several Requirements", function()
    it("shows one summary line and the summed count", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [CHEESE] = 12 } }), {}, CHEESE)
      assert.same({ "Needed for 2 Goals (hold Shift)", "Need 30, have 12" }, texts(lines))
      assert.same({ "yellow", "yellow" }, colors(lines))
    end)

    it("is green when the held count covers the sum", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [CHEESE] = 30 } }), {}, CHEESE)
      assert.same({ "green", "green" }, colors(lines))
    end)

    it("lists every Requirement with Shift, each coloured by its Phase", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [CHEESE] = 20 } }), {}, CHEESE, { shift = true })
      assert.same({
        "Needed for 2 Goals, need 30, have 20",
        "Cooking 300: 20 for Clamlette Surprise (Tanaris)",
        "Egg quest: 10 for Cheese for B",
      }, texts(lines))
      assert.same({ "yellow", "green", "yellow" }, colors(lines))
    end)

    it("is red throughout as a keep warning", function()
      local lines = Core.tooltip(data(), snapshot({ items = { [CHEESE] = 20 } }), {}, CHEESE, { shift = true, keep = true })
      assert.same("Keep: Needed for 2 Goals, need 30, have 20", lines[1].text)
      assert.same({ "red", "red", "red" }, colors(lines))
      local short = Core.tooltip(data(), snapshot(), {}, CHEESE, { keep = true })
      assert.same({ "Keep: Needed for 2 Goals (hold Shift)", "Need 30, have 0" }, texts(short))
    end)

    it("never adds more than two lines without Shift", function()
      for _, item in ipairs({ CHEESE, EGG }) do
        assert.is_true(#Core.tooltip(data(), snapshot(), {}, item) <= 2)
      end
    end)
  end)

  describe("nothing is shown", function()
    it("for an item no Requirement asks for", function()
      assert.same({}, Core.tooltip(data(), snapshot({ items = { [ROCK] = 3 } }), {}, ROCK))
    end)

    it("for an item whose Requirements are all Done", function()
      local done = snapshot({ completedQuests = { [QUEST_B] = true }, items = { [EGG] = 5 } })
      assert.same({}, Core.tooltip(data(), done, {}, EGG))
      assert.same({}, Core.tooltip(data(), done, {}, EGG, { keep = true }))
    end)

    it("for an item whose Requirement was marked done by hand", function()
      local plan = Core.markDone({}, "b-egg")
      assert.same({}, Core.tooltip(data(), snapshot(), plan, EGG))
    end)

    it("for an item whose only Goal is Untracked", function()
      local plan = Core.setGoalStatus({}, "egg-quest", Core.UNTRACKED)
      assert.same({}, Core.tooltip(data(), snapshot(), plan, EGG))
    end)
  end)

  it("still counts a Requirement whose gates are not met yet", function()
    local d = data()
    d.goals[2].requirements[2].gates = { minLevel = 50 }
    local lines = Core.tooltip(d, snapshot({ level = 20 }), {}, EGG)
    assert.same({ "Need 5, have 0", "Egg quest: Eggs for B" }, texts(lines))
  end)

  it("gives the same answer from a kept index", function()
    local d, s = data(), snapshot({ items = { [CHEESE] = 12 } })
    local index = Core.tooltipIndex(d, s, {})
    assert.same(Core.tooltip(d, s, {}, CHEESE, { shift = true }), Core.tooltipLines(index, CHEESE, { shift = true }))
  end)
end)

describe("keep warning", function()
  it("applies while a Requirement is Needed", function()
    assert.is_true(Core.keepWarning(data(), snapshot(), {}, EGG))
  end)

  it("applies while a Requirement is Held", function()
    assert.is_true(Core.keepWarning(data(), snapshot({ items = { [EGG] = 10 } }), {}, EGG))
  end)

  it("stops once every Requirement for the item is Done", function()
    assert.is_false(Core.keepWarning(data(), snapshot({ completedQuests = { [QUEST_B] = true } }), {}, EGG))
  end)

  it("never applies to an unrelated item", function()
    assert.is_false(Core.keepWarning(data(), snapshot(), {}, ROCK))
  end)

  it("protects 3 of 10 eggs looted while still collecting", function()
    assert.is_true(Core.keepWarning(data(), snapshot({ items = { [EGG] = 3 } }), {}, EGG))
  end)

  it("doesn't apply to an item only an Untracked Goal asks for", function()
    local plan = Core.setGoalStatus({}, "egg-quest", "Untracked")
    assert.is_false(Core.keepWarning(data(), snapshot(), plan, EGG))
  end)
end)

describe("keep items (bag borders at a vendor)", function()
  it("list every item with a Needed or Held Requirement", function()
    assert.same({ [CHEESE] = true, [EGG] = true }, Core.keepItems(data(), snapshot({ items = { [EGG] = 5 } }), {}))
  end)

  it("drop an item once its Requirements are Done", function()
    assert.same({ [CHEESE] = true }, Core.keepItems(data(), snapshot({ completedQuests = { [QUEST_B] = true } }), {}))
  end)

  it("are empty when everything is Done", function()
    assert.same({}, Core.keepItems(data(), snapshot({ completedQuests = { [QUEST_A] = true, [QUEST_B] = true } }), {}))
  end)
end)

describe("tooltip for the curated Cooking data", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/CoreTooltip.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Cooking.lua")
  local SWISS = 8932

  it("tells a cook what the Alterac Swiss is for", function()
    local cook = snapshot({ skills = { Cooking = { rank = 150, max = 225 } }, items = { [SWISS] = 12 } })
    local lines = ns.Core.tooltip(ns.Data, cook, {}, SWISS)
    assert.same("Need 20, have 12", lines[1].text)
    assert.same("yellow", lines[1].color)
    assert.truthy(lines[2].text:find("^Cooking 300: Clamlette Surprise"))
  end)

  it("says nothing to a character without Cooking", function()
    assert.same({}, ns.Core.tooltip(ns.Data, snapshot({ items = { [SWISS] = 12 } }), {}, SWISS))
  end)
end)
