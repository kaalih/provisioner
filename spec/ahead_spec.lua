local helper = require("spec.helper")
local ns = helper.load("Provisioner/Core.lua", "Provisioner/CoreTooltip.lua", "Provisioner/CoreWidget.lua", "Provisioner/CoreAhead.lua")
local Core = ns.Core

-- Daniel's case: the Sunken Temple chain runs through Rhapsody in the
-- Hinterlands, and its second step wants Roc Gizzards from Tanaris and
-- livers from Feralas.
local GIZZARD, IRONFUR, GRODDOC, TONIC, RUNECLOTH = 6257, 6258, 6259, 7000, 14048
local RHAPSODY = { type = "questgiver", zone = "The Hinterlands", faction = "Neutral", npc = "Rhapsody Shindigger", x = 26.9, y = 48.6 }

local function data()
  return {
    goals = {
      {
        id = "st",
        name = "Sunken Temple",
        group = "Dungeons",
        requirements = {
          { id = "st-1451", kind = "quest", quest = 1451, questName = "Rhapsody Shindigger", gates = { minLevel = 38 }, sources = { RHAPSODY } },
          {
            id = "st-1452", kind = "quest", quest = 1452, questName = "Rhapsody's Kalimdor Kocktail",
            gates = { minLevel = 38, questsDone = { 1451 } }, sources = { RHAPSODY },
            objectiveText = "Rhapsody Shindigger in The Hinterlands wants you to bring him 3 Roc Gizzards, 3 Groddoc Livers and 3 Ironfur Livers.",
            objectives = {
              { type = "item", item = GIZZARD, itemName = "Roc Gizzard", count = 3, questOnly = true, where = { { zone = "Tanaris", from = { "Roc", "Fire Roc" } } } },
              { type = "item", item = IRONFUR, itemName = "Ironfur Liver", count = 3, questOnly = true, where = { { zone = "Feralas", from = { "Ironfur Bear" } } } },
              { type = "item", item = GRODDOC, itemName = "Groddoc Liver", count = 3, questOnly = true, where = { { zone = "Feralas", from = { "Groddoc Ape" } } } },
              -- Made up: an item anyone can loot, so it can be gathered ahead.
              { type = "item", item = RUNECLOTH, itemName = "Bolt of Runecloth", count = 2, where = { { zone = "Tanaris", from = { "Coast Strider" } } } },
            },
          },
          {
            id = "st-9000", kind = "quest", quest = 9000, questName = "Tonic Run", gates = { minLevel = 38 }, sources = { RHAPSODY },
            objectives = {
              { type = "item", item = TONIC, itemName = "Bitter Tonic", count = 2, where = { { zone = "Tanaris", from = { "Sandfury Witch" } } } },
              { type = "kill", npc = 5649, npcName = "Sandfury Blood Drinker", count = 8, where = { { zone = "Tanaris" } } },
            },
          },
          { id = "st-priest", kind = "quest", quest = 9100, questName = "Priests only", gates = { class = "PRIEST" }, sources = { RHAPSODY },
            objectives = { { type = "kill", npc = 1, npcName = "Someone", count = 1, where = { { zone = "Tanaris" } } } } },
        },
      },
      {
        id = "far", name = "Untracked", group = "Dungeons", suggestWhen = { faction = "Horde" },
        requirements = {
          { id = "far-1", kind = "quest", quest = 9200, questName = "Horde quest", sources = { RHAPSODY },
            objectives = { { type = "kill", npc = 2, npcName = "Other", count = 1, where = { { zone = "Tanaris" } } } } },
        },
      },
    },
  }
end

local function snap(fields)
  local s = { class = "MAGE", faction = "Alliance", level = 44, zone = "Tanaris", completedQuests = {}, questLog = {}, items = {} }
  for k, v in pairs(fields or {}) do
    s[k] = v
  end
  return s
end

local function names(rows)
  local result = {}
  for _, row in ipairs(rows or {}) do
    result[#result + 1] = (row.itemName or row.npcName) .. "@" .. row.stage
  end
  return result
end

describe("Ahead", function()
  it("lists the items a later chain step needs that can be gathered before it is reached", function()
    local rows = Core.ahead(data(), snap(), {}).st
    -- Quest-only drops and kills wait for the quest to be in the log.
    assert.same({ "Bolt of Runecloth@later", "Bitter Tonic@next" }, names(rows))
    assert.equal("Rhapsody Shindigger", rows[1].after)
  end)

  it("keeps only the objectives in the zone asked for", function()
    local s = snap({ completedQuests = { [1451] = true }, questLog = { [1452] = true } })
    assert.same({ "Roc Gizzard@inLog", "Bolt of Runecloth@inLog", "Bitter Tonic@next" }, names(Core.ahead(data(), s, {}, "Tanaris").st))
    assert.same({ "Ironfur Liver@inLog", "Groddoc Liver@inLog" }, names(Core.ahead(data(), s, {}, "Feralas").st))
    assert.is_nil(Core.ahead(data(), snap(), {}, "Elwynn Forest").st)
  end)

  it("shows quest-only drops and kills once the quest is in the log, and drops a quest once it is turned in", function()
    local s = snap({ completedQuests = { [1451] = true }, questLog = { [1452] = true, [9000] = true } })
    assert.same({ "Roc Gizzard@inLog", "Bolt of Runecloth@inLog", "Bitter Tonic@inLog", "Sandfury Blood Drinker@inLog" }, names(Core.ahead(data(), s, {}, "Tanaris").st))
    s.questLog[9000] = nil
    s.completedQuests[1452] = true
    s.questLog = {}
    assert.same({ "Bitter Tonic@next" }, names(Core.ahead(data(), s, {}, "Tanaris").st))
  end)

  it("leaves out items held in full", function()
    local s = snap({ items = { [RUNECLOTH] = 2, [TONIC] = 1 } })
    local rows = Core.ahead(data(), s, {}, "Tanaris").st
    assert.same({ "Bitter Tonic@next" }, names(rows))
    assert.equal(1, rows[1].have)
  end)

  it("applies class gates and eases the level gate by a few levels", function()
    assert.is_nil(Core.ahead(data(), snap({ level = 32 }), {}).st)
    assert.equal(2, #Core.ahead(data(), snap({ level = 33 }), {}).st)
    assert.equal(2, #Core.ahead(data(), snap({ questLog = { [9100] = true } }), {}).st)
    assert.equal(3, #Core.ahead(data(), snap({ class = "PRIEST", questLog = { [9100] = true } }), {}).st)
  end)

  it("only covers Tracked Goals", function()
    assert.is_nil(Core.ahead(data(), snap(), {}).far)
    local plan = Core.setGoalStatus({}, "st", Core.UNTRACKED)
    assert.is_nil(Core.ahead(data(), snap(), plan).st)
  end)

  it("drops a quest the player marked done unless it is in the log", function()
    local plan = Core.markDone({}, "st-9000")
    assert.same({ "Bolt of Runecloth@later" }, names(Core.ahead(data(), snap(), plan, "Tanaris").st))
  end)
end)

describe("Ahead lines", function()
  local function row(fields)
    local r = { type = "item", itemName = "Roc Gizzard", count = 3, have = 0, questName = "Rhapsody's Kalimdor Kocktail",
      where = { { zone = "Tanaris", from = { "Roc", "Fire Roc", "Searing Roc" } } } }
    for k, v in pairs(fields or {}) do
      r[k] = v
    end
    return r
  end

  it("reads 'Collect 3 <item> from <mob> for <quest>' in the zone", function()
    assert.equal("Collect 0/3 Roc Gizzard from Roc, Fire Roc or Searing Roc for Rhapsody's Kalimdor Kocktail", Core.aheadText(row(), "Tanaris"))
  end)

  it("names the zone when elsewhere", function()
    assert.equal("Collect 1/3 Roc Gizzard in Tanaris for Rhapsody's Kalimdor Kocktail", Core.aheadText(row({ have = 1 }), "Feralas"))
    assert.equal("Kill 8 Sandfury Blood Drinker in Tanaris for Tonic Run",
      Core.aheadText({ type = "kill", npcName = "Sandfury Blood Drinker", count = 8, questName = "Tonic Run", where = { { zone = "Tanaris" } } }))
    assert.equal("Kill Sandfury Blood Drinker for Tonic Run",
      Core.aheadText({ type = "kill", npcName = "Sandfury Blood Drinker", questName = "Tonic Run", where = { { zone = "Tanaris" } } }, "Tanaris"))
  end)

  it("says where the quest stands", function()
    local giver = { npc = "Rhapsody Shindigger", zone = "The Hinterlands" }
    assert.equal("Later step, after Rhapsody Shindigger; from Rhapsody Shindigger, The Hinterlands",
      Core.aheadDetail(row({ stage = Core.LATER, after = "Rhapsody Shindigger", giver = giver })))
    assert.equal("Pick it up first: Rhapsody Shindigger, The Hinterlands", Core.aheadDetail(row({ stage = Core.NEXT, giver = giver })))
    assert.equal("In your quest log", Core.aheadDetail(row({ stage = Core.IN_LOG, questOnly = true })))
  end)
end)

describe("Ahead in Here, the banner, the widget and the tracker", function()
  it("counts for Here and the banner", function()
    local here = Core.here(data(), snap(), {})
    assert.equal(1, #here)
    assert.equal(0, #here[1].requirements)
    assert.equal(2, #here[1].ahead)
    -- The quest pickups have their giver in the Hinterlands, not Tanaris.
    assert.same({ zone = "Tanaris", count = 2 }, Core.banner(data(), snap(), {}, "Tanaris", {}))
  end)

  it("draws widget lines with the quest's objective text on hover", function()
    local widget = Core.hereWidget(data(), snap(), {}, {})
    assert.equal(2, widget.count)
    local line = widget.lines[2]
    assert.is_true(line.ahead)
    assert.equal("Collect 0/2 Bolt of Runecloth from Coast Strider for Rhapsody's Kalimdor Kocktail", line.text)
    assert.matches("Later step, after Rhapsody Shindigger", line.detail)
    local inLog = Core.hereWidget(data(), snap({ completedQuests = { [1451] = true }, questLog = { [1452] = true } }), {}, {})
    assert.equal("Collect 0/3 Roc Gizzard from Roc or Fire Roc for Rhapsody's Kalimdor Kocktail", inLog.lines[2].text)
    assert.equal("In your quest log", inLog.lines[2].detail)
    assert.matches("3 Roc Gizzards", line.tooltip)
    assert.equal("The Hinterlands", line.pin.zone)
  end)

  it("lists every zone's objectives in the tracker, even for a Goal with nothing else to show", function()
    local s = snap({ completedQuests = { [1451] = true }, questLog = { [1452] = true, [9000] = true }, items = { [TONIC] = 2 } })
    local tracker = Core.tracker(data(), s, {})
    assert.equal(1, #tracker)
    assert.equal(0, #tracker[1].requirements)
    assert.same({ "Roc Gizzard@inLog", "Ironfur Liver@inLog", "Groddoc Liver@inLog", "Bolt of Runecloth@inLog", "Sandfury Blood Drinker@inLog" }, names(tracker[1].ahead))
  end)
end)

describe("Ahead items in tooltips", function()
  it("shows an objective item and gives it the keep warning", function()
    local lines = Core.tooltip(data(), snap({ items = { [TONIC] = 1 } }), {}, TONIC)
    assert.same({ text = "Need 2, have 1", color = "yellow" }, lines[1])
    assert.same({ text = "Sunken Temple: Tonic Run (to pick up)", color = "yellow" }, lines[2])
    assert.is_true(Core.keepWarning(data(), snap({ items = { [TONIC] = 2 } }), {}, TONIC))
  end)

  it("watches objective items for the snapshot", function()
    assert.is_true(Core.watched(data()).items[GIZZARD])
  end)
end)
