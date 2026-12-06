local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local CHEESE, EGG, QUEST = 1001, 1002, 501

local ELAINE = { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine", npcId = 483, x = 50, y = 60 }
local BRUNO = { type = "vendor", zone = "Ironforge", faction = "Alliance", npc = "Bruno", x = 10, y = 20 }
local TRAINER = { type = "trainer", zone = "Ironforge", faction = "Alliance", npc = "Tom", x = 30, y = 40 }

local function item(id, itemId, sources)
  return { id = id, kind = "item", item = itemId, itemName = "Item " .. itemId, quantity = 5, purpose = id, doneWhen = { questTurnedIn = QUEST }, sources = sources }
end

local function data()
  return {
    goals = {
      {
        id = "a",
        name = "Goal A",
        requirements = {
          item("cheese", CHEESE, { ELAINE, BRUNO }),
          item("egg", EGG, { ELAINE }),
        },
      },
      {
        id = "b",
        name = "Goal B",
        requirements = {
          { id = "train", kind = "training", trainingName = "Swords", purpose = "p", doneWhen = { skill = "Swords" }, sources = { TRAINER } },
          item("drop", 1003, { { type = "drop", note = "Buzzards" } }),
          item("nocoords", 1004, { { type = "vendor", zone = "Darnassus", faction = "Alliance", npc = "X" } }),
          { id = "pickup", kind = "quest", quest = 700, questName = "Q", purpose = "p", sources = { { type = "questgiver", zone = "Ironforge", faction = "Alliance", x = 1, y = 2 } } },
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

local function summary(markers)
  local result = {}
  for _, m in ipairs(markers) do
    local ids = {}
    for _, r in ipairs(m.requirements) do
      ids[#ids + 1] = r.id
    end
    result[#result + 1] = m.zone .. ":" .. (m.npc or "") .. "=" .. table.concat(ids, ",")
  end
  return result
end

describe("map markers", function()
  it("are one per located vendor or trainer Source, across all zones", function()
    assert.are.same({ "Stormwind City:Elaine=cheese,egg", "Ironforge:Bruno=cheese", "Ironforge:Tom=train" }, summary(Core.mapMarkers(data(), snap(), {})))
  end)

  it("share one marker when two Requirements use the same Source", function()
    local m = Core.mapMarkers(data(), snap(), {})[1]
    assert.are.same({ 50, 60, 483, 2 }, { m.x, m.y, m.npcId, #m.requirements })
    assert.are.same({ "Item 1001", "Goal A", 5, "Buy" }, { m.requirements[1].name, m.requirements[1].goalName, m.requirements[1].quantity, m.requirements[1].action })
  end)

  it("leave out drops, Sources without coordinates and quest givers", function()
    for _, line in ipairs(summary(Core.mapMarkers(data(), snap(), {}))) do
      assert.is_nil(line:find("drop") or line:find("nocoords") or line:find("pickup"))
    end
  end)

  it("leave out Held and Done Requirements", function()
    local s = snap({ items = { [CHEESE] = 5 }, skills = { Swords = { rank = 1, max = 100 } } })
    assert.are.same({ "Stormwind City:Elaine=egg" }, summary(Core.mapMarkers(data(), s, {})))
    s.completedQuests = { [QUEST] = true }
    assert.are.same({}, summary(Core.mapMarkers(data(), s, {})))
  end)

  it("leave out Untracked and Snoozed Goals", function()
    local plan = Core.setGoalStatus(Core.setGoalStatus({}, "a", "Untracked"), "b", "Snoozed", 30)
    assert.are.same({}, summary(Core.mapMarkers(data(), snap(), plan)))
  end)
end)
