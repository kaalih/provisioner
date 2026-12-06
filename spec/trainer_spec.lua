local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CoreVendor.lua", "Provisioner/CoreTrainer.lua").Core

local TOMAS = { type = "trainer", zone = "Stormwind City", faction = "Alliance", npc = "Tomas", npcId = 1430 }

local function data()
  return {
    goals = {
      {
        id = "cooking",
        name = "Cooking 300",
        requirements = {
          { id = "expert", kind = "training", trainingName = "Expert Cooking", purpose = "Cooking past 225", doneWhen = { skill = "Cooking", max = 225 }, sources = { TOMAS } },
          { id = "artisan", kind = "training", trainingName = "Artisan Cooking", purpose = "Cooking past 300", doneWhen = { spellKnown = 9 }, gates = { minLevel = 35 }, sources = { { type = "trainer", zone = "Tanaris", faction = "Neutral", npc = "Dirge" } } },
        },
      },
      {
        id = "deadmines",
        name = "Deadmines",
        requirements = {
          { id = "pickup", kind = "quest", quest = 155, questName = "The Defias Brotherhood", purpose = "Leads to Deadmines", sources = { { type = "questgiver", zone = "Westfall", faction = "Alliance" } } },
        },
      },
      {
        id = "other",
        name = "Other",
        requirements = {
          { id = "pickup2", kind = "quest", quest = 155, questName = "The Defias Brotherhood", purpose = "Also for Other", sources = { { type = "questgiver", zone = "Westfall", faction = "Alliance" } } },
        },
      },
    },
  }
end

local function snap(fields)
  local s = { class = "MAGE", faction = "Alliance", level = 20, zone = "Stormwind City", completedQuests = {}, questLog = {}, items = {}, skills = { Cooking = { rank = 150, max = 150 } } }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function texts(lines)
  local result = {}
  for _, l in ipairs(lines) do
    result[#result + 1] = l.text
  end
  return result
end

describe("trainer lines", function()
  it("say what a listed trainer can teach for a Needed training", function()
    local lines = Core.trainerLines(data(), snap(), {}, { zone = "Stormwind City", npcId = 1430, npcName = "Tomas" })
    assert.are.same({ "You can learn Expert Cooking here" }, texts(lines))
    assert.are.same({ "expert", "Cooking 300", "Cooking past 225" }, { lines[1].requirementId, lines[1].goalName, lines[1].purpose })
  end)

  it("match by name in the zone when the NPC id can't be read", function()
    assert.are.same({ "You can learn Expert Cooking here" }, texts(Core.trainerLines(data(), snap(), {}, { zone = "Stormwind City", npcName = "Tomas" })))
  end)

  it("match a trainer that offers the training though no Source names it", function()
    local trainer = { zone = "Ironforge", npcName = "Someone", services = { ["Expert Cooking"] = true } }
    assert.are.same({ "You can learn Expert Cooking here" }, texts(Core.trainerLines(data(), snap(), {}, trainer)))
  end)

  it("show nothing at an unrelated trainer", function()
    assert.are.same({}, Core.trainerLines(data(), snap(), {}, { zone = "Stormwind City", npcId = 99, npcName = "Other", services = { Fireball = true } }))
  end)

  it("show nothing once the training is Done, or while gated", function()
    local trained = snap({ skills = { Cooking = { rank = 150, max = 225 } } })
    assert.are.same({}, Core.trainerLines(data(), trained, {}, { zone = "Stormwind City", npcId = 1430 }))
    assert.are.same({}, Core.trainerLines(data(), snap(), {}, { zone = "Tanaris", npcName = "Dirge" }))
  end)

  it("show nothing for an Untracked Goal", function()
    local plan = Core.setGoalStatus({}, "cooking", "Untracked")
    assert.are.same({}, Core.trainerLines(data(), snap(), plan, { zone = "Stormwind City", npcId = 1430 }))
  end)
end)

describe("quest giver line", function()
  it("explains why a Needed quest pickup matters, naming every Goal", function()
    assert.are.same({ text = "Leads to Deadmines", goals = { "Deadmines", "Other" } }, Core.questLine(data(), snap(), {}, 155))
  end)

  it("is nil for an unrelated quest", function()
    assert.is_nil(Core.questLine(data(), snap(), {}, 999))
  end)

  it("is nil once the quest is accepted or for Untracked Goals", function()
    assert.is_nil(Core.questLine(data(), snap({ questLog = { [155] = true } }), {}, 155))
    local plan = Core.setGoalStatus(Core.setGoalStatus({}, "deadmines", "Untracked"), "other", "Untracked")
    assert.is_nil(Core.questLine(data(), snap(), plan, 155))
  end)
end)
