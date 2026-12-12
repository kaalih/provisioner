local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CorePlan.lua", "Provisioner/CoreWidget.lua").Core

local GIVER = { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Scout", x = 1, y = 2 }
local VENDOR = { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine", x = 50, y = 60 }

local function data()
  return {
    goals = {
      {
        id = "dm",
        name = "Deadmines",
        group = "Dungeons",
        requirements = {
          { id = "pickup", kind = "quest", quest = 600, questName = "Red Silk Bandanas", sources = { GIVER } },
          {
            id = "eggs", kind = "item", item = 1002, itemName = "Egg", quantity = 5,
            doneWhen = { questTurnedIn = 601 }, sources = { VENDOR },
          },
          { id = "salt", kind = "item", item = 1003, itemName = "Salt", quantity = 1, sources = { VENDOR } },
          { id = "expert", kind = "training", trainingName = "Expert Cooking", doneWhen = { spellKnown = 7 }, sources = { VENDOR } },
        },
      },
    },
  }
end

local function snap(fields)
  local s = { class = "MAGE", faction = "Alliance", level = 20, zone = "Stormwind City", completedQuests = {}, questLog = {}, items = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function rowsById(goals)
  local found = {}
  for _, goal in ipairs(goals) do
    for _, row in ipairs(goal.requirements) do
      found[row.requirementId] = row
    end
  end
  return found
end

describe("the quest a row is about", function()
  it("is the quest to pick up, not yet in the log", function()
    local row = rowsById(Core.tracker(data(), snap(), {})).pickup
    assert.equal(600, row.logQuest)
    assert.is_false(row.inLog)
  end)

  it("is the quest an item is turned in for, in the log once accepted", function()
    local row = rowsById(Core.tracker(data(), snap({ questLog = { [601] = true } }), {})).eggs
    assert.equal(601, row.logQuest)
    assert.is_true(row.inLog)
  end)

  it("is none for an item with no quest or a training", function()
    local rows = rowsById(Core.tracker(data(), snap(), {}))
    assert.is_nil(rows.salt.logQuest)
    assert.is_nil(rows.expert.logQuest)
  end)

  it("reaches the Here widget lines", function()
    local widget = Core.hereWidget(data(), snap({ questLog = { [601] = true } }), {}, {})
    local byId = {}
    for _, line in ipairs(widget.lines) do
      if line.type == "objective" then
        byId[line.requirementId] = line
      end
    end
    assert.equal(600, byId.pickup.logQuest)
    assert.is_false(byId.pickup.inLog)
    assert.equal(601, byId.eggs.logQuest)
    assert.is_true(byId.eggs.inLog)
    assert.equal("Red Silk Bandanas", byId.pickup.name)
  end)

  it("reaches the Plan editor's next Requirements", function()
    local tabs = Core.planTabs(data(), snap({ questLog = { [601] = true } }), {})
    local available
    for _, tab in ipairs(tabs) do
      for _, entry in ipairs(tab.goals or {}) do
        if entry.id == "dm" then
          available = entry.available
        end
      end
    end
    assert.is_not_nil(available)
    local byId = {}
    for _, row in ipairs(available) do
      byId[row.requirementId] = row
    end
    assert.equal(600, byId.pickup.logQuest)
    assert.is_true(byId.eggs.inLog)
  end)
end)
