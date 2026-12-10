local helper = require("spec.helper")

describe("curated Cooking data", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Cooking.lua")
  local Core, data = ns.Core, ns.Data

  local function character(fields)
    local s = { class = "MAGE", faction = "Alliance", level = 10, completedQuests = {}, questLog = {}, items = {} }
    for k, v in pairs(fields) do
      s[k] = v
    end
    return s
  end

  local COOK = { skills = { Cooking = { rank = 1, max = 75 } } }

  local function cook(fields)
    local c = character(COOK)
    for k, v in pairs(fields) do
      c[k] = v
    end
    return c
  end

  it("shows nothing for Cooking 300 to a character without Cooking", function()
    assert.are.equal(0, #Core.tracker(data, character({}), {}))
    assert.is_nil(Core.shoppingList(data, character({ items = { [8932] = 3 } }), {})[8932])
  end)

  it("asks a fresh cook to buy 20 Alterac Swiss in Stormwind for Cooking 300", function()
    local tracker = Core.tracker(data, cook({}), {})
    assert.are.equal(1, #tracker)
    assert.are.equal("Cooking 300", tracker[1].name)
    local row = tracker[1].requirements[1]
    assert.are.same(
      { "Buy", 20, "Alterac Swiss", 0, "Stormwind City", "Needed" },
      { row.action, row.quantity, row.itemName, row.have, row.sources[1].zone, row.phase }
    )
  end)

  it("names no Stormwind vendor to a Horde cook", function()
    local row = Core.tracker(data, cook({ faction = "Horde" }), {})[1].requirements[1]
    assert.are.same({}, row.sources)
    assert.are.equal("Get", row.action)
  end)

  it("is Held at 20 cheese and gone once Clamlette Surprise is turned in", function()
    assert.are.equal("Held", Core.tracker(data, cook({ items = { [8932] = 20 } }), {})[1].requirements[1].phase)
    assert.are.equal(0, #Core.tracker(data, cook({ completedQuests = { [6610] = true } }), {}))
  end)
end)

describe("the real curated data", function()
  local files = { "Provisioner/Core.lua", "Provisioner/DataCheck.lua", "Provisioner/Data/Data.lua" }
  -- Every data file the TOC loads, so a new data set is checked without
  -- touching this spec.
  for line in io.lines("Provisioner/Provisioner.toc") do
    local path = line:match("^(Data\\.+%.lua)%s*$")
    if path and path ~= "Data\\Data.lua" then
      files[#files + 1] = "Provisioner/" .. path:gsub("\\", "/")
    end
  end
  local ns = helper.load(unpack(files))

  it("loads at least one data set", function()
    assert.is_true(#ns.Data.sets > 0)
  end)

  it("passes the data check, with a client version stamp on every set", function()
    assert.are.same({}, ns.DataCheck.check(ns.Data))
  end)
end)

describe("curated Dungeons data", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Dungeons.lua")
  local Core, data = ns.Core, ns.Data

  local function character(faction, level)
    return { class = "WARRIOR", faction = faction, level = level, completedQuests = {}, questLog = {}, items = {} }
  end

  local function goalNamed(tracker, name)
    for _, goal in ipairs(tracker) do
      if goal.name == name then
        return goal
      end
    end
  end

  it("shows a level 15 Alliance character the Deadmines quests in Stormwind and Westfall", function()
    local goal = goalNamed(Core.tracker(data, character("Alliance", 15), {}), "The Deadmines")
    assert.is_not_nil(goal)
    local zones = {}
    for _, row in ipairs(goal.requirements) do
      zones[row.sources[1].zone] = true
    end
    assert.is_true(zones["Stormwind City"])
    assert.is_true(zones["Westfall"])
  end)

  it("suggests dungeon Goals by faction only", function()
    assert.is_nil(goalNamed(Core.tracker(data, character("Horde", 15), {}), "The Deadmines"))
    assert.is_not_nil(goalNamed(Core.tracker(data, character("Horde", 15), {}), "Wailing Caverns"))
  end)

  it("leads through every step of a chain, not only its last one", function()
    local function names(snapshot)
      local out = {}
      for _, row in ipairs(goalNamed(Core.tracker(data, snapshot, {}), "Sunken Temple").requirements) do
        out[row.name] = true
      end
      return out
    end
    local start = names(character("Alliance", 47))
    assert.is_true(start["Screecher Spirits"])
    assert.is_nil(start["The Ancient Egg"])
    assert.is_nil(start["The God Hakkar"])

    local midway = character("Alliance", 47)
    midway.completedQuests = { [3520] = true, [3527] = true }
    midway.questLog = { [4787] = true }
    local shown = names(midway)
    assert.is_nil(shown["The Ancient Egg"]) -- accepted, so Done
    assert.is_nil(shown["The God Hakkar"]) -- waits for The Ancient Egg

    midway.questLog, midway.completedQuests[4787] = {}, true
    assert.is_true(names(midway)["The God Hakkar"])
  end)

  it("hides a quest until the character reaches its level", function()
    assert.is_nil(goalNamed(Core.tracker(data, character("Alliance", 10), {}), "Gnomeregan"))
  end)

  it("tells a character in Tanaris with Rhapsody's Kalimdor Kocktail that its Roc Gizzards drop there", function()
    local ahead = helper.load("Provisioner/Core.lua", "Provisioner/CoreAhead.lua", "Provisioner/Data/Data.lua", "Provisioner/Data/Dungeons.lua")
    local tanaris = character("Alliance", 44)
    -- Roc Gizzards drop only with the quest, so they show once it is in the log.
    tanaris.completedQuests = { [1451] = true }
    tanaris.questLog = { [1452] = true }
    local rows = ahead.Core.ahead(ahead.Data, tanaris, {}, "Tanaris")["dungeons-sunken-temple-alliance"]
    local found
    for _, row in ipairs(rows or {}) do
      if row.quest == 1452 and row.itemName == "Roc Gizzard" then
        found = row
      end
    end
    assert.is_not_nil(found)
    assert.equal(3, found.count)
    assert.equal("Collect 0/3 Roc Gizzard from Roc, Fire Roc or Searing Roc for Rhapsody's Kalimdor Kocktail", ahead.Core.aheadText(found, "Tanaris"))
  end)
end)
