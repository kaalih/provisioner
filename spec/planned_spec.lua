local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua").Core

local CHEESE, QUEST, PRE = 1001, 501, 601

local function data()
  return {
    goals = {
      {
        id = "cooking",
        name = "Cooking",
        group = "Professions",
        suggestWhen = { profession = "Cooking" },
        requirements = {
          {
            id = "cheese",
            kind = "item",
            item = CHEESE,
            itemName = "Cheese",
            quantity = 20,
            doneWhen = { questTurnedIn = QUEST },
            gates = { profession = { name = "Cooking", skill = 225 } },
            sources = { { type = "vendor", zone = "Stormwind City" } },
          },
          {
            id = "late",
            kind = "quest",
            quest = QUEST,
            questName = "Late",
            gates = { profession = { name = "Cooking", skill = 225 }, minLevel = 40 },
            sources = { { type = "questgiver", zone = "Tanaris" } },
          },
          {
            id = "after",
            kind = "quest",
            quest = 502,
            questName = "After",
            gates = { profession = { name = "Cooking", skill = 1 }, questsDone = { PRE } },
            sources = { { type = "questgiver", zone = "Tanaris" } },
          },
        },
      },
      {
        id = "mining",
        name = "Mining",
        group = "Professions",
        suggestWhen = { profession = "Mining" },
        requirements = {
          { id = "pick", kind = "quest", quest = 503, questName = "Pick", sources = { { type = "questgiver", zone = "Z" } } },
        },
      },
    },
  }
end

local function gatherer(fields)
  local s = { class = "WARRIOR", faction = "Alliance", level = 30, skills = { Mining = { rank = 100, max = 150 } }, completedQuests = {}, questLog = {}, items = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function rows(snap, plan)
  local result = {}
  for _, goal in ipairs(Core.tracker(data(), snap, plan)) do
    for _, row in ipairs(goal.requirements) do
      result[row.requirementId] = row
    end
  end
  return result
end

local PLANNED = Core.addPlannedProfession({}, "Cooking")

describe("Planned professions", function()
  it("put the profession's Goals in the Plan, marked planned", function()
    local entries = {}
    for _, e in ipairs(Core.plan(data(), gatherer(), PLANNED)) do
      entries[e.id] = e
    end
    assert.are.same({ true, true, true }, { entries.cooking.tracked, entries.cooking.suggested, entries.cooking.planned })
    assert.is_false(entries.mining.planned)
  end)

  it("are not in the Plan without being planned", function()
    assert.is_nil(rows(gatherer(), {}).cheese)
  end)

  it("skip profession skill gates, so items show at skill 0, and carry a planned flag", function()
    local row = rows(gatherer(), PLANNED).cheese
    assert.are.same({ "Needed", true }, { row.phase, row.planned })
  end)

  it("still apply the level gate", function()
    assert.is_nil(rows(gatherer({ level = 39 }), PLANNED).late)
    assert.is_not_nil(rows(gatherer({ level = 40 }), PLANNED).late)
  end)

  it("still apply quest gates", function()
    assert.is_nil(rows(gatherer(), PLANNED).after)
    assert.is_not_nil(rows(gatherer({ completedQuests = { [PRE] = true } }), PLANNED).after)
  end)

  it("count toward the Shopping list", function()
    assert.are.equal(20, Core.shoppingList(data(), gatherer(), PLANNED)[CHEESE].missing)
  end)

  it("use the real skill once the profession is learned, and the rows are no longer planned", function()
    local learned = gatherer({ skills = { Mining = { rank = 100, max = 150 }, Cooking = { rank = 10, max = 75 } } })
    assert.is_nil(rows(learned, PLANNED).cheese)
    local skilled = gatherer({ skills = { Cooking = { rank = 225, max = 300 } } })
    assert.is_false(rows(skilled, PLANNED).cheese.planned)
  end)

  it("are kept in the Plan state when professions are learned or dropped", function()
    local professions = Core.professions(data(), gatherer({ skills = {} }), PLANNED)
    assert.are.same({ name = "Cooking", learned = false, planned = true }, professions[1])
    assert.are.same({ name = "Mining", learned = false, planned = false }, professions[2])
    local afterLearning = Core.professions(data(), gatherer({ skills = { Cooking = { rank = 1, max = 75 } } }), PLANNED)
    assert.are.same({ name = "Cooking", learned = true, planned = true }, afterLearning[1])
  end)

  it("can be removed, and adding or removing returns a new Plan state", function()
    local removed = Core.removePlannedProfession(PLANNED, "Cooking")
    assert.is_nil(rows(gatherer(), removed).cheese)
    assert.is_true(PLANNED.planned.Cooking)
    assert.is_nil(removed.planned.Cooking)
  end)

  it("leave a Goal the player set alone", function()
    local plan = Core.setGoalStatus(PLANNED, "cooking", "Untracked")
    assert.is_nil(rows(gatherer(), plan).cheese)
  end)
end)
