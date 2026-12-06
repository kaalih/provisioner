-- Snapshot's skill line readers are plain Lua: they take the client's count
-- and info functions as arguments, so the return shapes Forever might use are
-- tested here without the client.
local helper = require("spec.helper")
local Snapshot = helper.load("Provisioner/Snapshot.lua").Snapshot

local function lines(list)
  return function()
    return #list
  end, function(i)
    local line = list[i]
    if type(line) == "table" and line.multi then
      return unpack(line.multi)
    end
    return line
  end
end

describe("Snapshot.readSkillLine", function()
  it("reads Classic multiple returns", function()
    local name, isHeader, rank, max = Snapshot.readSkillLine("Cooking", false, nil, 150, 0, 0, 225)
    assert.are.equal("Cooking", name)
    assert.is_false(isHeader)
    assert.are.equal(150, rank)
    assert.are.equal(225, max)
  end)

  it("reads a table with skillName, skillRank and skillMaxRank", function()
    local name, isHeader, rank, max = Snapshot.readSkillLine({ skillName = "Riding", isHeader = false, skillRank = 75, skillMaxRank = 75 })
    assert.are.same({ "Riding", false, 75, 75 }, { name, isHeader, rank, max })
  end)

  it("reads a table with name, rank and maxRank", function()
    local name, _, rank, max = Snapshot.readSkillLine({ name = "Swords", rank = 40, maxRank = 200 })
    assert.are.same({ "Swords", 40, 200 }, { name, rank, max })
  end)

  it("returns nothing for nil or junk", function()
    assert.is_nil(Snapshot.readSkillLine(nil))
    assert.is_nil(Snapshot.readSkillLine(42))
  end)
end)

describe("Snapshot.readSkillLines", function()
  it("skips headers and keeps rank and max by name", function()
    local skills = {}
    local count, info = lines({
      { multi = { "Professions", true } },
      { multi = { "Cooking", false, true, 150, 0, 0, 225 } },
      { skillName = "Fishing", skillRank = 1, skillMaxRank = 75 },
    })
    assert.are.equal(2, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({ Cooking = { rank = 150, max = 225 }, Fishing = { rank = 1, max = 75 } }, skills)
  end)

  it("returns 0 when every line is empty, so the caller falls back", function()
    local skills = {}
    local count, info = lines({ false, false })
    assert.are.equal(0, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({}, skills)
  end)

  it("returns 0 when the count call errors", function()
    assert.are.equal(0, Snapshot.readSkillLines({}, function() error("no") end, function() end))
  end)

  it("keeps what it read before an info call errors", function()
    local skills = {}
    local calls = 0
    local added = Snapshot.readSkillLines(skills, function() return 3 end, function(i)
      calls = calls + 1
      if i == 2 then
        error("bad index")
      end
      return "Cooking", false, nil, 10, 0, 0, 75
    end)
    assert.are.equal(1, added)
    assert.are.equal(2, calls)
    assert.are.same({ rank = 10, max = 75 }, skills.Cooking)
  end)

  it("keeps a line already read by an earlier source", function()
    local skills = { Cooking = { rank = 5, max = 75 } }
    local count, info = lines({ { multi = { "Cooking", false, true, 1, 0, 0, 1 } } })
    assert.are.equal(0, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({ rank = 5, max = 75 }, skills.Cooking)
  end)
end)
