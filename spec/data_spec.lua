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
