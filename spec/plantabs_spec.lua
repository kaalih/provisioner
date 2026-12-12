local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CorePlan.lua").Core

local VALDRED = { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Valdred", x = 50, y = 50 }
local THRALL = { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Thrall" }

local function quest(id, questId, gates, source)
  return { id = id, kind = "quest", quest = questId, questName = "Quest " .. questId, gates = gates, sources = { source or VALDRED } }
end

local function data()
  return {
    goals = {
      { id = "cooking", name = "Cooking", group = "Professions", suggestWhen = { profession = "Cooking" }, requirements = {} },
      { id = "felsteed", name = "Felsteed", group = "Class", suggestWhen = { class = "WARLOCK" }, requirements = {} },
      {
        id = "stratholme-a",
        name = "Stratholme",
        group = "Dungeons",
        suggestWhen = { faction = "Alliance" },
        requirements = { quest("strat-1", 301, { minLevel = 55 }) },
      },
      {
        id = "deadmines-a",
        name = "The Deadmines",
        group = "Dungeons",
        suggestWhen = { faction = "Alliance" },
        requirements = {
          quest("dm-1", 101, { minLevel = 14 }),
          quest("dm-2", 102, { minLevel = 18 }),
          quest("dm-3", 103, { minLevel = 14, questsDone = { 101 } }),
          quest("dm-4", 104, { minLevel = 10 }),
        },
      },
      {
        id = "wc-a",
        name = "Wailing Caverns",
        group = "Dungeons",
        suggestWhen = { faction = "Alliance" },
        requirements = { quest("wc-1", 201, { minLevel = 14 }) },
      },
      {
        id = "rfc-h",
        name = "Ragefire Chasm",
        group = "Dungeons",
        suggestWhen = { faction = "Horde" },
        requirements = { quest("rfc-1", 401, { minLevel = 9 }, THRALL) },
      },
      {
        id = "custom",
        name = "Custom",
        group = "Dungeons",
        suggestWhen = { faction = "Alliance" },
        levelRange = { 30, 40 },
        requirements = {},
      },
      { id = "riding", name = "Riding", group = "Riding", requirements = {} },
      { id = "weapons", name = "Weapons", group = "Weapon skills", requirements = {} },
    },
  }
end

local function snapshot(fields)
  local s = { class = "WARLOCK", faction = "Alliance", level = 16, zone = "Ironforge", skills = {}, completedQuests = {}, questLog = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function tab(tabs, group)
  for _, t in ipairs(tabs) do
    if t.group == group then
      return t
    end
  end
end

local function names(goals)
  local result = {}
  for _, g in ipairs(goals) do
    result[#result + 1] = g.name
  end
  return result
end

local function goal(tabs, id)
  for _, t in ipairs(tabs) do
    for _, g in ipairs(t.goals) do
      if g.id == id then
        return g
      end
    end
  end
end

describe("Core.planTabs", function()
  it("gives one tab per group in Core.GROUPS order", function()
    local tabs = Core.planTabs(data(), snapshot(), {})
    local groups = {}
    for _, t in ipairs(tabs) do
      groups[#groups + 1] = t.group
    end
    assert.same(Core.GROUPS, groups)
  end)

  it("sorts dungeons by level range, then name", function()
    local tabs = Core.planTabs(data(), snapshot(), {})
    assert.same({ "The Deadmines", "Wailing Caverns", "Custom", "Stratholme" }, names(tab(tabs, "Dungeons").goals))
  end)

  it("takes the level range from the quests' minimum levels, or the Goal's own levelRange", function()
    local tabs = Core.planTabs(data(), snapshot(), {})
    local dm = goal(tabs, "deadmines-a")
    assert.equal(10, dm.levelMin)
    assert.equal(18, dm.levelMax)
    local custom = goal(tabs, "custom")
    assert.equal(30, custom.levelMin)
    assert.equal(40, custom.levelMax)
  end)

  it("leaves out the other faction's dungeons", function()
    local tabs = Core.planTabs(data(), snapshot(), {})
    assert.is_nil(goal(tabs, "rfc-h"))
    local horde = Core.planTabs(data(), snapshot({ faction = "Horde" }), {})
    assert.same({ "Ragefire Chasm" }, names(tab(horde, "Dungeons").goals))
  end)

  it("lists the available Requirements and counts the later ones", function()
    local tabs = Core.planTabs(data(), snapshot(), {})
    local dm = goal(tabs, "deadmines-a")
    local ids = {}
    for _, row in ipairs(dm.available) do
      ids[#ids + 1] = row.requirementId
    end
    -- dm-2 waits on level 18, dm-3 on quest 101.
    assert.same({ "dm-1", "dm-4" }, ids)
    assert.equal(2, dm.later)
    local row = dm.available[1]
    assert.equal("Pick up", row.action)
    assert.equal("Quest 101", row.name)
    assert.equal("Valdred", row.sources[1].npc)
    assert.equal(VALDRED, row.waypoint)
  end)

  it("opens the next chain step once the one before is done, drops Done ones and keeps Active ones", function()
    local tabs = Core.planTabs(data(), snapshot({ completedQuests = { [101] = true }, questLog = { [104] = true } }), {})
    local dm = goal(tabs, "deadmines-a")
    local ids = {}
    for _, row in ipairs(dm.available) do
      ids[#ids + 1] = row.requirementId
    end
    assert.same({ "dm-3", "dm-4" }, ids)
    assert.equal("Active", dm.available[2].action)
    assert.equal(1, dm.later)
  end)

  it("lists Requirements for Untracked and Snoozed Goals too", function()
    local plan = Core.setGoalStatus({}, "deadmines-a", "Untracked")
    local dm = goal(Core.planTabs(data(), snapshot(), plan), "deadmines-a")
    assert.equal("Untracked", dm.status)
    assert.equal(2, #dm.available)
  end)

  it("keeps the Plan entry fields the editor shows", function()
    local plan = Core.setGoalStatus({}, "felsteed", "Snoozed", 40)
    local felsteed = goal(Core.planTabs(data(), snapshot(), plan), "felsteed")
    assert.equal("Snoozed", felsteed.status)
    assert.equal(40, felsteed.snoozeLevel)
    assert.is_true(felsteed.suggested)
    assert.is_true(felsteed.changed)
  end)

  it("carries the Planned profession list on the Professions tab only", function()
    local tabs = Core.planTabs(data(), snapshot(), { planned = { Cooking = true } })
    local professions = tab(tabs, "Professions").professions
    assert.equal("Cooking", professions[1].name)
    assert.is_true(professions[1].planned)
    assert.is_nil(tab(tabs, "Class").professions)
  end)

  it("keeps data order outside the Dungeons tab", function()
    local d = data()
    table.insert(d.goals, { id = "alpha", name = "Alpha", group = "Class", requirements = {} })
    assert.same({ "Felsteed", "Alpha" }, names(tab(Core.planTabs(d, snapshot(), {}), "Class").goals))
  end)
end)

describe("Core.planTabs on the curated dungeon data", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/CorePlan.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Dungeons.lua")

  for _, faction in ipairs({ "Alliance", "Horde" }) do
    it("gives every " .. faction .. " dungeon a level range, lowest first", function()
      local s = { class = "MAGE", faction = faction, level = 1, completedQuests = {}, questLog = {}, items = {} }
      local dungeons
      for _, t in ipairs(ns.Core.planTabs(ns.Data, s, {})) do
        if t.group == "Dungeons" then
          dungeons = t.goals
        end
      end
      assert.is_true(#dungeons > 10)
      local previous = 0
      for _, g in ipairs(dungeons) do
        assert.is_number(g.levelMin, g.name)
        assert.is_true(g.levelMin >= previous, g.name)
        previous = g.levelMin
      end
    end)
  end
end)
