local helper = require("spec.helper")

local ns = helper.load("Provisioner/Core.lua", "Provisioner/DataCheck.lua", "Provisioner/Data/Data.lua")
local DataCheck, Core = ns.DataCheck, ns.Core

local function itemReq()
  return {
    id = "cheese",
    kind = "item",
    item = 8932,
    itemName = "Alterac Swiss",
    quantity = 20,
    purpose = "Cooking 300 quest",
    doneWhen = { questTurnedIn = 6610 },
    sources = { { type = "vendor", zone = "Stormwind City", faction = "Alliance" } },
  }
end

local function goal(req)
  return { id = "cooking-300", name = "Cooking 300", group = "Professions", suggestWhen = { profession = "Cooking" }, requirements = { req } }
end

local function data(set)
  return { sets = { set } }
end

local function set(req, fields)
  local s = { name = "Test", clientVersion = "1.60.1", goals = { goal(req or itemReq()) } }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function problems(req, fields)
  return DataCheck.check(data(set(req, fields)))
end

local function mentions(list, text)
  for _, p in ipairs(list) do
    if p:find(text, 1, true) then
      return true
    end
  end
  return false
end

describe("data check", function()
  it("passes well-formed data", function()
    assert.are.same({}, problems())
  end)

  it("fails an unknown Requirement kind", function()
    local req = itemReq()
    req.kind = "action"
    assert.is_true(mentions(problems(req), "unknown Requirement kind action"))
  end)

  it("fails an item without a quantity", function()
    local req = itemReq()
    req.quantity = nil
    assert.is_true(mentions(problems(req), "no quantity"))
  end)

  it("fails a Requirement without Sources", function()
    local req = itemReq()
    req.sources = {}
    assert.is_true(mentions(problems(req), "no Sources"))
  end)

  it("fails a vendor, trainer or quest giver Source without a zone, but not a drop", function()
    local req = itemReq()
    req.sources = { { type = "trainer", faction = "Alliance" } }
    assert.is_true(mentions(problems(req), "Source has no zone"))
    req.sources = { { type = "drop", note = "Buzzards in Westfall" } }
    assert.are.same({}, problems(req))
  end)

  it("passes a race gate of one race or a list, and fails a malformed one", function()
    local req = itemReq()
    req.gates = { race = "Dwarf" }
    assert.are.same({}, problems(req))
    req.gates = { race = { "Dwarf", "Human" } }
    assert.are.same({}, problems(req))
    for _, bad in ipairs({ "", {}, { "Dwarf", 3 }, 7 }) do
      req.gates = { race = bad }
      assert.is_true(mentions(problems(req), "race gate must be"))
    end
  end)

  it("passes suggestWhen.race of one race or a list, and fails a malformed one", function()
    local s = set()
    s.goals[1].suggestWhen.race = { "Orc", "Troll" }
    assert.are.same({}, DataCheck.check(data(s)))
    s.goals[1].suggestWhen.race = {}
    assert.is_true(mentions(DataCheck.check(data(s)), "suggestWhen.race must be"))
  end)

  it("fails a missing version stamp", function()
    assert.is_true(mentions(problems(nil, { clientVersion = "" }), "no clientVersion stamp"))
  end)

  it("fails a missing faction where it matters: NPC Sources and dungeon Goals", function()
    local req = itemReq()
    req.sources[1].faction = nil
    assert.is_true(mentions(problems(req), "needs faction"))
    local dungeon = set()
    dungeon.goals[1].group = "Dungeons"
    dungeon.goals[1].suggestWhen = {}
    assert.is_true(mentions(DataCheck.check(data(dungeon)), "dungeon Goal needs suggestWhen.faction"))
  end)

  it("fails quest and training Requirements without what they are about", function()
    assert.is_true(mentions(problems({ id = "q", kind = "quest", purpose = "p", sources = { { type = "drop", note = "n" } } }), "no quest id"))
    assert.is_true(mentions(problems({ id = "t", kind = "training", trainingName = "Swords", purpose = "p", sources = { { type = "drop", note = "n" } } }), "no Done condition"))
  end)

  it("fails duplicate Requirement ids and unknown groups", function()
    local s = set()
    s.goals[2] = { id = "other", name = "Other", group = "Misc", requirements = { itemReq() } }
    local list = DataCheck.check(data(s))
    assert.is_true(mentions(list, "duplicate Requirement id cheese"))
    assert.is_true(mentions(list, "unknown group Misc"))
  end)

  it("fails no data at all", function()
    assert.is_true(mentions(DataCheck.check({ sets = {} }), "no data sets"))
  end)
end)

describe("adding a Goal", function()
  it("needs data only: a new set's Goal shows in the tracker", function()
    local fresh = helper.load("Provisioner/Core.lua", "Provisioner/DataCheck.lua", "Provisioner/Data/Data.lua")
    fresh.Data.addSet({
      name = "Riding",
      clientVersion = "1.60.1",
      goals = {
        {
          id = "riding-40",
          name = "Riding",
          group = "Riding",
          requirements = {
            {
              id = "riding-40-train",
              kind = "training",
              trainingName = "Apprentice Riding",
              purpose = "Your first mount",
              doneWhen = { skill = "Riding" },
              gates = { minLevel = 40 },
              sources = { { type = "trainer", zone = "Elwynn Forest", faction = "Alliance" } },
            },
          },
        },
      },
    })
    assert.are.same({}, fresh.DataCheck.check(fresh.Data))
    local snap = { class = "MAGE", faction = "Alliance", level = 40, completedQuests = {}, questLog = {}, items = {} }
    local tracker = fresh.Core.tracker(fresh.Data, snap, {})
    assert.are.same({ "Train", "Apprentice Riding" }, { tracker[1].requirements[1].action, tracker[1].requirements[1].name })
  end)
end)
