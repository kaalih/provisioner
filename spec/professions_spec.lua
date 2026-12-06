local helper = require("spec.helper")

describe("curated profession data (draft)", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Professions.lua")
  local Core, data = ns.Core, ns.Data

  local function character(fields)
    local s = { class = "MAGE", faction = "Alliance", level = 10, completedQuests = {}, questLog = {}, items = {}, skills = {} }
    for k, v in pairs(fields) do
      s[k] = v
    end
    return s
  end

  local function goalNamed(tracker, name)
    for _, goal in ipairs(tracker) do
      if goal.name == name then
        return goal
      end
    end
  end

  local function rowIds(goal)
    local ids = {}
    for _, row in ipairs(goal.requirements) do
      ids[#ids + 1] = row.requirementId
    end
    return ids
  end

  it("asks a level 10 tailor at skill 50 to train Journeyman, but not Expert yet", function()
    local tailor = character({ skills = { Tailoring = { rank = 50, max = 75 } } })
    local goal = goalNamed(Core.tracker(data, tailor, {}), "Tailoring ranks")
    assert.are.same({ "professions-tailoring-journeyman" }, rowIds(goal))
  end)

  it("names only trainers a Horde character can use", function()
    local tailor = character({ faction = "Horde", skills = { Tailoring = { rank = 50, max = 75 } } })
    local row = goalNamed(Core.tracker(data, tailor, {}), "Tailoring ranks").requirements[1]
    assert.is_true(#row.sources > 0)
    for _, source in ipairs(row.sources) do
      assert.are_not.equal("Alliance", source.faction)
    end
  end)

  it("shows each faction its own Triage quest at First Aid 225 and level 35", function()
    local medic = { level = 35, skills = { ["First Aid"] = { rank = 225, max = 225 } } }
    local alliance = rowIds(goalNamed(Core.tracker(data, character(medic), {}), "First Aid ranks"))
    medic.faction = "Horde"
    local horde = rowIds(goalNamed(Core.tracker(data, character(medic), {}), "First Aid ranks"))
    assert.are.same({ "professions-first-aid-artisan-quest-alliance", "professions-first-aid-artisan" }, alliance)
    assert.are.same({ "professions-first-aid-artisan-quest-horde", "professions-first-aid-artisan" }, horde)
  end)

  it("tells a fresh cook to keep Giant Eggs for Clamlette Surprise", function()
    local cook = character({ skills = { Cooking = { rank = 1, max = 75 } } })
    local ids = rowIds(goalNamed(Core.tracker(data, cook, {}), "Cooking ranks"))
    assert.is_truthy(table.concat(ids, " "):find("professions-cooking-giant-egg", 1, true))
  end)
end)
