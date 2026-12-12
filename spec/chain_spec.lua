local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CorePlan.lua", "Provisioner/CoreWidget.lua").Core

local GIVER = { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Scout", x = 1, y = 2 }

local function quest(id, questId, before)
  return {
    id = id, kind = "quest", quest = questId, questName = "Quest " .. questId,
    gates = before and { questsDone = before } or nil, sources = { GIVER },
  }
end

-- 1 -> 2 -> 3 -> 4, and 2 -> 5 (a branch); 9 stands alone.
local function data()
  return {
    goals = {
      {
        id = "dm",
        name = "Deadmines",
        group = "Dungeons",
        requirements = {
          quest("q1", 1), quest("q2", 2, { 1 }), quest("q3", 3, { 2 }),
          quest("q4", 4, { 3 }), quest("q5", 5, { 2 }), quest("q9", 9),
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

describe("chain follow-up count", function()
  it("counts every later step of a chain, branches included, once each", function()
    assert.same({ [1] = 4, [2] = 3, [3] = 1 }, Core.chainCounts(data().goals[1]))
  end)

  it("reaches tracker rows, and only quests that lead somewhere", function()
    local rows = {}
    for _, row in ipairs(Core.tracker(data(), snap({ completedQuests = { [1] = true } }), {})[1].requirements) do
      rows[row.requirementId] = row
    end
    assert.equal(3, rows.q2.chainAfter)
    assert.is_nil(rows.q9.chainAfter)
  end)

  it("reads +N quests, singular for one", function()
    assert.equal(" +3 quests", Core.chainText({ chainAfter = 3 }))
    assert.equal(" +1 quest", Core.chainText({ chainAfter = 1 }))
    assert.equal("", Core.chainText({}))
  end)

  it("shows in the Here widget and the Plan editor", function()
    local widget = Core.hereWidget(data(), snap(), {}, {})
    assert.equal("Pick up Quest 1 +4 quests", widget.lines[2].text)
    local entry = Core.planTabs(data(), snap(), {})[3].goals[1]
    assert.equal("dm", entry.id)
    assert.equal(4, entry.available[1].chainAfter)
  end)
end)
