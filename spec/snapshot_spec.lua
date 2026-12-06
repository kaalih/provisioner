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
    assert.are.same({
      Cooking = { rank = 150, max = 225, kind = "secondary" },
      Fishing = { rank = 1, max = 75, kind = "secondary" },
    }, skills)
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
    assert.are.same({ rank = 10, max = 75, kind = "secondary" }, skills.Cooking)
  end)

  it("keeps a line already read by an earlier source", function()
    local skills = { Cooking = { rank = 5, max = 75 } }
    local count, info = lines({ { multi = { "Cooking", false, true, 1, 0, 0, 1 } } })
    assert.are.equal(0, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({ rank = 5, max = 75 }, skills.Cooking)
  end)
end)

describe("Snapshot.skillKind", function()
  it("decides by skill line id first", function()
    assert.are.equal("profession", Snapshot.skillKind("Whatever", 171))
    assert.are.equal("secondary", Snapshot.skillKind("Cooking", 185))
    assert.are.equal("riding", Snapshot.skillKind("Riding", 762))
    assert.are.equal("weapon", Snapshot.skillKind("Axes", 44))
  end)

  it("drops an unknown id unless the other checks keep it", function()
    assert.is_nil(Snapshot.skillKind("Affliction", 355))
    assert.is_nil(Snapshot.skillKind("Cloth", 415))
    assert.are.equal("secondary", Snapshot.skillKind("Cooking", 3))
  end)

  it("decides by category when there is no id", function()
    assert.are.equal("profession", Snapshot.skillKind("Mining", nil, 11))
    assert.are.equal("secondary", Snapshot.skillKind("First Aid", nil, 9))
    assert.is_nil(Snapshot.skillKind("Affliction", nil, 7))
    assert.is_nil(Snapshot.skillKind("Cloth", nil, 8))
    assert.is_nil(Snapshot.skillKind("Language: Orcish", nil, 10))
  end)

  it("keeps a weapon category line only if the Weapon skills Goal trains it", function()
    assert.are.equal("weapon", Snapshot.skillKind("Staves", nil, 6))
    assert.is_nil(Snapshot.skillKind("Defense", nil, 6))
    assert.is_nil(Snapshot.skillKind("Unarmed", nil, 6))
  end)

  it("keeps an abandonable line as a profession", function()
    assert.are.equal("profession", Snapshot.skillKind("Herbalism", nil, nil, 1))
    assert.are.equal("profession", Snapshot.skillKind("Some New Craft", nil, nil, true))
  end)

  it("falls back to the English name", function()
    assert.are.equal("profession", Snapshot.skillKind("Tailoring"))
    assert.are.equal("secondary", Snapshot.skillKind("Fishing"))
    assert.are.equal("weapon", Snapshot.skillKind("One-Handed Swords"))
    assert.are.equal("weapon", Snapshot.skillKind("Swords"))
    assert.is_nil(Snapshot.skillKind("Affliction"))
    assert.is_nil(Snapshot.skillKind("Cloth"))
    assert.is_nil(Snapshot.skillKind("Defense"))
  end)
end)

describe("Snapshot.readSkillLines filtering", function()
  -- A warlock's skill frame on the Classic API: headers, class and talent
  -- lines, professions, weapons, armor and languages.
  local warlock = {
    { multi = { "Class Skills", true } },
    { multi = { "Affliction", false, nil, 1, 0, 0, 1 } },
    { multi = { "Demonology", false, nil, 1, 0, 0, 1 } },
    { multi = { "Professions", true } },
    { multi = { "Tailoring", false, nil, 120, 0, 0, 150, 1 } },
    { multi = { "Enchanting", false, nil, 80, 0, 0, 150, 1 } },
    { multi = { "Secondary Skills", true } },
    { multi = { "Cooking", false, nil, 40, 0, 0, 75, nil } },
    { multi = { "Weapon Skills", true } },
    { multi = { "Daggers", false, nil, 60, 0, 0, 100, nil } },
    { multi = { "Defense", false, nil, 100, 0, 0, 100, nil } },
    { multi = { "Unarmed", false, nil, 1, 0, 0, 100, nil } },
    { multi = { "Armor Proficiencies", true } },
    { multi = { "Cloth", false, nil, 1, 0, 0, 1, nil } },
    { multi = { "Languages", true } },
    { multi = { "Language: Common", false, nil, 300, 0, 0, 300, nil } },
  }

  it("keeps only professions, trained weapons and riding on the Classic API", function()
    local skills = {}
    local count, info = lines(warlock)
    assert.are.equal(4, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({
      Tailoring = { rank = 120, max = 150, kind = "profession" },
      Enchanting = { rank = 80, max = 150, kind = "profession" },
      Cooking = { rank = 40, max = 75, kind = "secondary" },
      Daggers = { rank = 60, max = 100, kind = "weapon" },
    }, skills)
  end)

  it("filters C_SkillInfo tables by id and category", function()
    local skills = {}
    local count, info = lines({
      { skillLineName = "Affliction", skillLineID = 355, skillLineCategory = 7, skillLineRank = 1, skillLineMaxRank = 1 },
      { skillLineName = "Cloth", skillLineID = 415, skillLineCategory = 8, skillLineRank = 1, skillLineMaxRank = 1 },
      { skillLineName = "Mining", skillLineID = 186, skillLineCategory = 11, skillLineRank = 30, skillLineMaxRank = 75 },
      { skillLineName = "Riding", skillLineID = 762, skillLineRank = 75, skillLineMaxRank = 75 },
      { skillLineName = "Fishing", categoryID = 9, skillLineRank = 5, skillLineMaxRank = 75 },
    })
    assert.are.equal(3, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({
      Mining = { rank = 30, max = 75, kind = "profession" },
      Riding = { rank = 75, max = 75, kind = "riding" },
      Fishing = { rank = 5, max = 75, kind = "secondary" },
    }, skills)
  end)

  it("returns 0 when nothing is kept, so the caller tries the next source", function()
    local skills = {}
    local count, info = lines({ { multi = { "Affliction", false, nil, 1, 0, 0, 1 } } })
    assert.are.equal(0, Snapshot.readSkillLines(skills, count, info))
    assert.are.same({}, skills)
  end)
end)

describe("weapon skills the character knows", function()
  local ns = helper.load(
    "Provisioner/Snapshot.lua",
    "Provisioner/Core.lua",
    "Provisioner/Data/Data.lua",
    "Provisioner/Data/RidingWeapons.lua"
  )
  local Core, data = ns.Core, ns.Data

  local function phaseOf(snapshot, requirementId)
    for _, goal in ipairs(Core.goals(data, snapshot, {})) do
      for _, row in ipairs(goal.requirements) do
        if row.requirementId == requirementId then
          return row.phase
        end
      end
    end
  end

  local function warrior(skillLines)
    local skills = {}
    local count, info = lines(skillLines)
    ns.Snapshot.readSkillLines(skills, count, info)
    return {
      class = "WARRIOR", faction = "Alliance", level = 20,
      completedQuests = {}, questLog = {}, items = {}, spells = {}, skills = skills,
    }
  end

  it("stores the client's Swords under the data's One-Handed Swords", function()
    local skills = {}
    local count, info = lines({ { multi = { "Swords", false, nil, 50, 0, 0, 100 } } })
    ns.Snapshot.readSkillLines(skills, count, info)
    assert.are.same({ ["One-Handed Swords"] = { rank = 50, max = 100, kind = "weapon" } }, skills)
  end)

  it("stores a C_SkillInfo line by id under the data's name", function()
    local skills = {}
    local count, info = lines({ { skillLineName = "Sabres", skillLineID = 43, skillLineRank = 5, skillLineMaxRank = 100 } })
    ns.Snapshot.readSkillLines(skills, count, info)
    assert.are.same({ ["One-Handed Swords"] = { rank = 5, max = 100, kind = "weapon" } }, skills)
  end)

  it("counts the One-Handed Swords training Done when the client calls it Swords", function()
    local snapshot = warrior({
      { multi = { "Weapon Skills", true } },
      { multi = { "Swords", false, nil, 50, 0, 0, 100 } },
    })
    assert.are.equal("Done", phaseOf(snapshot, "weapons-one-handed-swords"))
    assert.are.equal("Needed", phaseOf(snapshot, "weapons-two-handed-swords"))
  end)

  it("counts it Done when the client already says One-Handed Swords", function()
    local snapshot = warrior({ { multi = { "One-Handed Swords", false, nil, 50, 0, 0, 100 } } })
    assert.are.equal("Done", phaseOf(snapshot, "weapons-one-handed-swords"))
  end)
end)
