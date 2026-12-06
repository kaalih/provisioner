local helper = require("spec.helper")
local Core = helper.load("Provisioner/Core.lua", "Provisioner/CoreWidget.lua").Core

local CHEESE, QUEST = 1001, 501

local SW_VENDOR = { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine", x = 50, y = 60 }
local SW_TRAINER = { type = "trainer", zone = "Stormwind City", faction = "Alliance", npc = "Stephen" }
local IF_VENDOR = { type = "vendor", zone = "Ironforge", faction = "Alliance", npc = "Bruno", x = 10, y = 20 }
local DROP = { type = "drop", note = "Buzzards" }

local function data()
  return {
    goals = {
      {
        id = "cooking",
        name = "Cooking 300",
        requirements = {
          {
            id = "cheese", kind = "item", item = CHEESE, itemName = "Cheese", quantity = 20,
            doneWhen = { questTurnedIn = QUEST }, sources = { IF_VENDOR, SW_VENDOR },
          },
          { id = "egg", kind = "item", item = 1002, itemName = "Egg", quantity = 5, sources = { DROP } },
          { id = "expert", kind = "training", trainingName = "Expert Cooking", doneWhen = { spellKnown = 7 }, sources = { SW_TRAINER } },
        },
      },
      {
        id = "dm",
        name = "Deadmines",
        requirements = {
          { id = "pickup", kind = "quest", quest = 600, questName = "Red Silk Bandanas", sources = { { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Scout", x = 1, y = 2 } } },
        },
      },
      {
        id = "far",
        name = "Far away",
        requirements = {
          { id = "far", kind = "quest", quest = 700, questName = "Elsewhere", sources = { IF_VENDOR } },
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

local function texts(widget)
  local result = {}
  for _, line in ipairs(widget.lines) do
    result[#result + 1] = line.type .. ": " .. line.text
  end
  return result
end

describe("Here widget", function()
  it("lists Here grouped by Goal as quest-style objectives", function()
    local widget = Core.hereWidget(data(), snap({ items = { [CHEESE] = 3 } }), {})
    assert.are.same({
      "goal: Cooking 300",
      "objective: Buy 3/20 Cheese",
      "objective: Train Expert Cooking",
      "goal: Deadmines",
      "objective: Pick up Red Silk Bandanas",
    }, texts(widget))
    assert.are.equal("Stormwind City", widget.zone)
    assert.are.equal(3, widget.count)
  end)

  it("names the NPC in this zone and pins the located Source here first", function()
    local lines = Core.hereWidget(data(), snap(), {}).lines
    assert.are.equal("Elaine", lines[2].detail)
    assert.are.equal(SW_VENDOR, lines[2].pin)
    assert.are.equal("Stephen", lines[3].detail)
    assert.is_nil(lines[3].pin) -- the trainer has no coordinates
  end)

  it("hides a collapsed Goal's objectives but keeps its header and count", function()
    local widget = Core.hereWidget(data(), snap(), {}, { cooking = true })
    assert.are.same({ "goal: Cooking 300", "goal: Deadmines", "objective: Pick up Red Silk Bandanas" }, texts(widget))
    assert.is_true(widget.lines[1].collapsed)
    assert.are.equal(2, widget.lines[1].count)
    assert.are.equal(3, widget.count)
  end)

  it("only shows the given zone", function()
    assert.are.same({ "goal: Cooking 300", "objective: Buy 0/20 Cheese", "goal: Far away", "objective: Pick up Elsewhere" },
      texts(Core.hereWidget(data(), snap(), {}, nil, "Ironforge")))
  end)

  it("leaves out Held and Done Requirements", function()
    local widget = Core.hereWidget(data(), snap({ items = { [CHEESE] = 20 }, questLog = { [600] = true } }), {})
    assert.are.same({ "goal: Cooking 300", "objective: Train Expert Cooking" }, texts(widget))
  end)

  it("is empty when nothing is Needed here", function()
    local widget = Core.hereWidget(data(), snap(), {}, nil, "Tanaris")
    assert.are.same({}, widget.lines)
    assert.are.equal(0, widget.count)
  end)

  it("marks a Planned profession's rows", function()
    local d = data()
    d.goals[1].suggestWhen = { profession = "Cooking" }
    local widget = Core.hereWidget(d, snap(), { planned = { Cooking = true } })
    assert.are.equal("Buy 0/20 Cheese (planned)", widget.lines[2].text)
  end)
end)
