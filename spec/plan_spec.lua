local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local QUEST = 501

local function goal(id, group, suggestWhen)
  return {
    id = id,
    name = id,
    group = group,
    suggestWhen = suggestWhen,
    requirements = {
      { id = id .. "-q", kind = "quest", quest = QUEST, questName = "Q", sources = { { type = "questgiver", zone = "Z" } } },
    },
  }
end

local function data()
  return {
    goals = {
      goal("cooking", "Professions", { profession = "Cooking" }),
      goal("mining", "Professions", { profession = "Mining" }),
      goal("felsteed", "Class", { class = "WARLOCK" }),
      goal("paladin-mount", "Class", { class = { "PALADIN" } }),
      goal("dwarf-priest", "Class", { class = "PRIEST", race = { "Dwarf", "Human" } }),
      goal("deadmines", "Dungeons", { faction = "Alliance" }),
      goal("ragefire", "Dungeons", { faction = "Horde" }),
      goal("riding", "Riding", nil),
      goal("weapons", "Weapon skills", {}),
    },
  }
end

local function warlock(fields)
  local s = {
    class = "WARLOCK",
    faction = "Alliance",
    level = 20,
    skills = { Cooking = { rank = 50, max = 75 } },
    completedQuests = {},
    questLog = {},
    items = {},
  }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function entries(snap, plan)
  local result = {}
  for _, e in ipairs(Core.plan(data(), snap, plan or {})) do
    result[e.id] = e
  end
  return result
end

local function trackedIds(snap, plan)
  local ids = {}
  for _, e in ipairs(Core.plan(data(), snap, plan or {})) do
    if e.tracked then
      ids[#ids + 1] = e.id
    end
  end
  return ids
end

describe("Suggested Goals", function()
  it("are learned professions, own class, own faction's dungeons, riding and weapon skills", function()
    assert.are.same({ "cooking", "felsteed", "deadmines", "riding", "weapons" }, trackedIds(warlock()))
  end)

  it("follow class and faction", function()
    assert.are.same(
      { "paladin-mount", "ragefire", "riding", "weapons" },
      trackedIds(warlock({ class = "PALADIN", faction = "Horde", skills = {} }))
    )
  end)

  it("follow race: a race-specific class Goal is suggested only for its races", function()
    local priest = { class = "PRIEST", skills = {} }
    priest.race = "Dwarf"
    assert.are.same({ "dwarf-priest", "deadmines", "riding", "weapons" }, trackedIds(warlock(priest)))
    priest.race = "NightElf"
    assert.are.same({ "deadmines", "riding", "weapons" }, trackedIds(warlock(priest)))
    assert.is_false(entries(warlock(priest))["dwarf-priest"].suggested)
  end)

  it("mark each Goal as suggested or not, and not set by the player", function()
    local e = entries(warlock())
    assert.is_true(e.cooking.suggested)
    assert.is_false(e.mining.suggested)
    assert.are.same({ "Tracked", "Untracked" }, { e.cooking.status, e.mining.status })
    assert.is_false(e.cooking.set)
    assert.is_false(e.cooking.changed)
  end)

  it("lists every Goal in data order with its group", function()
    local plan = Core.plan(data(), warlock(), {})
    assert.are.equal(9, #plan)
    assert.are.same({ "cooking", "Professions" }, { plan[1].id, plan[1].group })
  end)
end)

describe("Goal status", function()
  it("Untracked set by the player turns off a suggested Goal and marks it changed", function()
    local plan = Core.setGoalStatus({}, "cooking", "Untracked")
    local e = entries(warlock(), plan).cooking
    assert.are.same({ "Untracked", true, true, false }, { e.status, e.set, e.changed, e.tracked })
  end)

  it("Tracked set by the player turns on a Goal that is not suggested", function()
    local e = entries(warlock(), Core.setGoalStatus({}, "mining", "Tracked")).mining
    assert.are.same({ true, true }, { e.tracked, e.changed })
  end)

  it("setting the same status as the suggestion is set but not changed", function()
    local e = entries(warlock(), Core.setGoalStatus({}, "cooking", "Tracked")).cooking
    assert.are.same({ true, false }, { e.set, e.changed })
  end)

  it("Snoozed behaves as Untracked below its level and as Tracked from it", function()
    local plan = Core.setGoalStatus({}, "felsteed", "Snoozed", 40)
    local below = entries(warlock({ level = 39 }), plan).felsteed
    local at = entries(warlock({ level = 40 }), plan).felsteed
    assert.are.same({ "Snoozed", 40, false }, { below.status, below.snoozeLevel, below.tracked })
    assert.is_true(at.tracked)
  end)

  it("Snoozed needs a level, and unknown statuses are refused", function()
    assert.has_error(function()
      Core.setGoalStatus({}, "felsteed", "Snoozed")
    end)
    assert.has_error(function()
      Core.setGoalStatus({}, "felsteed", "Hidden")
    end)
  end)

  it("returns a new Plan state and leaves the old one as it was", function()
    local old = { goals = { riding = { status = "Untracked" } }, markedDone = { x = true } }
    local new = Core.setGoalStatus(old, "cooking", "Untracked")
    assert.is_nil(old.goals.cooking)
    assert.are.same({ x = true }, new.markedDone)
    assert.are.equal("Untracked", new.goals.riding.status)
  end)
end)

describe("Reset to suggested", function()
  it("clears every Goal the player set and keeps marked-done Requirements", function()
    local plan = Core.setGoalStatus(Core.setGoalStatus({ markedDone = { x = true } }, "cooking", "Untracked"), "mining", "Tracked")
    local reset = Core.resetToSuggested(plan)
    assert.are.same({ "cooking", "felsteed", "deadmines", "riding", "weapons" }, trackedIds(warlock(), reset))
    assert.are.same({ x = true }, reset.markedDone)
    assert.is_false(entries(warlock(), reset).cooking.set)
  end)
end)

describe("learning and dropping a profession", function()
  it("learning one turns its Goals on", function()
    local snap = warlock({ skills = { Cooking = { rank = 50, max = 75 }, Mining = { rank = 1, max = 75 } } })
    assert.is_true(entries(snap).mining.tracked)
  end)

  it("dropping one turns off only Goals the player never set", function()
    local plan = Core.setGoalStatus({}, "cooking", "Tracked")
    local dropped = warlock({ skills = { Mining = { rank = 1, max = 75 } } })
    local e = entries(dropped, plan)
    assert.is_true(e.cooking.tracked)
    assert.is_false(e.cooking.suggested)
    assert.is_true(e.cooking.changed)
    assert.is_true(e.mining.tracked)
  end)

  it("never changes a Goal the player set to Untracked", function()
    local plan = Core.setGoalStatus({}, "mining", "Untracked")
    local learned = warlock({ skills = { Mining = { rank = 1, max = 75 } } })
    assert.is_false(entries(learned, plan).mining.tracked)
  end)
end)

describe("only Tracked Goals feed the tracker and Shopping list", function()
  it("leaves Untracked and Snoozed Goals out", function()
    local d = {
      goals = {
        { id = "a", name = "a", requirements = { { id = "a-i", kind = "item", item = 1, itemName = "I", quantity = 2, sources = {} } } },
        { id = "b", name = "b", requirements = { { id = "b-i", kind = "item", item = 1, itemName = "I", quantity = 3, sources = {} } } },
        { id = "c", name = "c", requirements = { { id = "c-i", kind = "item", item = 1, itemName = "I", quantity = 5, sources = {} } } },
      },
    }
    local plan = Core.setGoalStatus(Core.setGoalStatus({}, "b", "Untracked"), "c", "Snoozed", 60)
    local snap = warlock()
    assert.are.equal(2, Core.shoppingList(d, snap, plan)[1].total)
    local tracker = Core.tracker(d, snap, plan)
    assert.are.same({ 1, "a" }, { #tracker, tracker[1].id })
  end)
end)
