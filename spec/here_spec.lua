local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local CHEESE, EGG, QUEST = 1001, 1002, 501

local function req(id, kind, sources, extra)
  local r = { id = id, kind = kind, purpose = id, sources = sources }
  if kind == "item" then
    r.item, r.itemName, r.quantity, r.doneWhen = CHEESE, "Cheese", 5, { questTurnedIn = QUEST }
  elseif kind == "quest" then
    r.quest, r.questName = 600, "Quest"
  end
  for k, v in pairs(extra or {}) do
    r[k] = v
  end
  return r
end

local SW_VENDOR = { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine", x = 50, y = 60 }
local SW_NOCOORDS = { type = "trainer", zone = "Stormwind City", faction = "Alliance" }
local IF_VENDOR = { type = "vendor", zone = "Ironforge", faction = "Alliance", npc = "Bruno", x = 10, y = 20 }
local DROP = { type = "drop", note = "Buzzards" }

local function data()
  return {
    goals = {
      {
        id = "a",
        name = "A",
        requirements = {
          req("cheese", "item", { SW_VENDOR, IF_VENDOR }),
          req("egg", "item", { DROP }, { item = EGG, itemName = "Egg" }),
          req("pickup", "quest", { { type = "questgiver", zone = "Stormwind City", faction = "Alliance" } }),
        },
      },
      {
        id = "b",
        name = "B",
        requirements = {
          req("train", "training", { SW_NOCOORDS }, { trainingName = "T", doneWhen = { spellKnown = 7 } }),
          req("late", "quest", { IF_VENDOR }, { quest = 601, gates = { minLevel = 50 } }),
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

local function ids(goals)
  local result = {}
  for _, goal in ipairs(goals) do
    for _, row in ipairs(goal.requirements) do
      result[#result + 1] = row.requirementId
    end
  end
  return result
end

describe("Here", function()
  it("lists Needed Requirements with a vendor, trainer or quest giver Source in the zone", function()
    assert.are.same({ "cheese", "pickup", "train" }, ids(Core.here(data(), snap(), {})))
  end)

  it("uses the snapshot's zone unless given one", function()
    assert.are.same({ "cheese" }, ids(Core.here(data(), snap(), {}, "Ironforge")))
  end)

  it("never counts drop Sources", function()
    local d = data()
    d.goals[1].requirements[1].sources = { DROP }
    assert.are.same({ "pickup", "train" }, ids(Core.here(d, snap(), {})))
  end)

  it("leaves out Held, Done and gated Requirements", function()
    local s = snap({ level = 60, zone = "Ironforge", items = { [CHEESE] = 5 } })
    assert.are.same({ "late" }, ids(Core.here(data(), s, {})))
    s.completedQuests = { [601] = true }
    assert.are.same({}, ids(Core.here(data(), s, {})))
  end)

  it("leaves out Goals that aren't Tracked", function()
    local plan = Core.setGoalStatus({}, "a", "Untracked")
    assert.are.same({ "train" }, ids(Core.here(data(), snap(), plan)))
  end)

  it("leaves out Sources of the other faction", function()
    assert.are.same({}, ids(Core.here(data(), snap({ faction = "Horde" }), {})))
  end)
end)

describe("zone banner", function()
  it("shows the number of things to do in the zone", function()
    assert.are.same({ zone = "Stormwind City", count = 3 }, Core.banner(data(), snap(), {}, nil, {}))
  end)

  it("shows at most once per zone per session", function()
    assert.is_nil(Core.banner(data(), snap(), {}, "Stormwind City", { ["Stormwind City"] = true }))
    assert.is_not_nil(Core.banner(data(), snap(), {}, "Ironforge", { ["Stormwind City"] = true }))
  end)

  it("doesn't show where only drops are", function()
    local d = { goals = { { id = "g", name = "G", requirements = { req("egg", "item", { DROP }) } } } }
    assert.is_nil(Core.banner(d, snap(), {}, nil, {}))
  end)

  it("doesn't show when Here is empty", function()
    assert.is_nil(Core.banner(data(), snap({ zone = "Darnassus" }), {}, nil, {}))
  end)
end)

describe("waypoints", function()
  local function row(id, s)
    for _, goal in ipairs(Core.tracker(data(), s or snap(), {})) do
      for _, r in ipairs(goal.requirements) do
        if r.requirementId == id then
          return r
        end
      end
    end
  end

  it("point at a located Source, preferring the character's zone", function()
    assert.are.equal("Elaine", row("cheese").waypoint.npc)
    assert.are.equal("Bruno", row("cheese", snap({ zone = "Ironforge" })).waypoint.npc)
  end)

  it("are missing for Sources without coordinates and for drops", function()
    assert.is_nil(row("train").waypoint)
    assert.is_nil(row("egg").waypoint)
  end)
end)
