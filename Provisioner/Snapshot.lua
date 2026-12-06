-- Game layer: builds the character snapshot the core reads. Only the item,
-- quest and spell ids the curated data mentions are queried.

local _, ns = ...

local Snapshot = {}
ns.Snapshot = Snapshot

-- Quests turned in this session. QUEST_TURNED_IN can fire before
-- C_QuestLog.IsQuestFlaggedCompleted reports the quest, so remember it here.
local turnedIn = {}

function Snapshot.noteTurnedIn(questId)
  if questId then
    turnedIn[questId] = true
  end
end

-- Skill lines (professions, weapon skills, riding) by name. Headers are
-- skipped. Forever 1.60.1 added C_SkillInfo.GetNumSkillLines and
-- C_SkillInfo.GetSkillLineInfo (warcraft.wiki.gg, Patch 1.60.1/API changes);
-- their return shape isn't documented yet, so both a table and Classic-style
-- multiple returns are read. When that API is missing, errors or yields no
-- skill line, the Classic globals are read instead, and GetProfessions fills
-- in what both missed. Needs an in-game check (/prov skills).
--
-- Only the skill lines a Goal can use are kept: primary and secondary
-- professions, the weapon skills the Weapon skills Goal trains, and Riding.
-- Class and talent lines (Affliction), armor proficiencies (Cloth),
-- languages, Defense and the like are dropped (#47).

-- Kept skill lines by SkillLine id (Classic ids, wowhead classic and
-- warcraft.wiki.gg SkillLine.dbc). Names are the English client names; a
-- weapon line also lists the name the curated data uses where they differ,
-- last. A kept line is stored under that last name, so the client's "Swords"
-- matches the Weapon skills Goal's "One-Handed Swords".
local SKILL_LINES = {
  [171] = { kind = "profession", names = { "Alchemy" } },
  [164] = { kind = "profession", names = { "Blacksmithing" } },
  [333] = { kind = "profession", names = { "Enchanting" } },
  [202] = { kind = "profession", names = { "Engineering" } },
  [182] = { kind = "profession", names = { "Herbalism" } },
  [165] = { kind = "profession", names = { "Leatherworking" } },
  [186] = { kind = "profession", names = { "Mining" } },
  [393] = { kind = "profession", names = { "Skinning" } },
  [197] = { kind = "profession", names = { "Tailoring" } },
  [185] = { kind = "secondary", names = { "Cooking" } },
  [129] = { kind = "secondary", names = { "First Aid" } },
  [356] = { kind = "secondary", names = { "Fishing" } },
  [762] = { kind = "riding", names = { "Riding" } },
  [45] = { kind = "weapon", names = { "Bows" } },
  [226] = { kind = "weapon", names = { "Crossbows" } },
  [173] = { kind = "weapon", names = { "Daggers" } },
  [473] = { kind = "weapon", names = { "Fist Weapons" } },
  [46] = { kind = "weapon", names = { "Guns" } },
  [44] = { kind = "weapon", names = { "Axes", "One-Handed Axes" } },
  [54] = { kind = "weapon", names = { "Maces", "One-Handed Maces" } },
  [43] = { kind = "weapon", names = { "Swords", "One-Handed Swords" } },
  [229] = { kind = "weapon", names = { "Polearms" } },
  [136] = { kind = "weapon", names = { "Staves" } },
  [176] = { kind = "weapon", names = { "Thrown" } },
  [172] = { kind = "weapon", names = { "Two-Handed Axes" } },
  [160] = { kind = "weapon", names = { "Two-Handed Maces" } },
  [55] = { kind = "weapon", names = { "Two-Handed Swords" } },
}

local KIND_BY_NAME, DATA_NAME = {}, {}
for _, line in pairs(SKILL_LINES) do
  for _, name in ipairs(line.names) do
    KIND_BY_NAME[name] = line.kind
    DATA_NAME[name] = line.names[#line.names]
  end
end

--- The name the curated data uses for a skill line: by its id when known,
--- else by its client name; otherwise the client name unchanged.
function Snapshot.dataName(name, id)
  local line = SKILL_LINES[tonumber(id) or 0]
  if line then
    return line.names[#line.names]
  end
  return DATA_NAME[name] or name
end

-- SkillLine categories (SkillLineCategory.dbc): 6 weapon, 9 secondary,
-- 11 profession. Other categories (class, armor, language, ...) are dropped.
local KIND_BY_CATEGORY = { [9] = "secondary", [11] = "profession" }
local WEAPON_CATEGORY = 6

--- What a skill line is for: "profession", "secondary", "weapon", "riding",
--- or nil for a line no Goal uses. Decided by skill line id when the client
--- gives a known one, else its category, else whether it can be unlearned
--- (only primary professions can), else its English name. A weapon line known
--- only by category is kept only if the Weapon skills Goal trains it. An
--- unknown id falls through to the other checks, in case the field the
--- client calls an id is something else.
function Snapshot.skillKind(name, id, category, isAbandonable)
  id, category = tonumber(id), tonumber(category)
  local line = id and SKILL_LINES[id]
  if line then
    return line.kind
  end
  if category and category > 0 then
    if category == WEAPON_CATEGORY then
      return KIND_BY_NAME[name] == "weapon" and "weapon" or nil
    end
    return KIND_BY_CATEGORY[category] or KIND_BY_NAME[name] == "riding" and "riding" or nil
  end
  if isAbandonable == true or isAbandonable == 1 then
    return "profession"
  end
  return KIND_BY_NAME[name]
end

--- One skill line's info, as a table or Classic-style multiple returns
--- (skillName, isHeader, isExpanded, skillRank, numTempPoints,
--- skillModifier, skillMaxRank, isAbandonable, ...), read as name, isHeader,
--- rank, maxRank, then id, category and isAbandonable where the client gives
--- them. Plain Lua, so it is tested outside the client.
function Snapshot.readSkillLine(first, ...)
  if type(first) == "table" then
    local t = first
    local name = t.skillName or t.name or t.skillLineName
    local rank = t.skillRank or t.rank or t.skillLevel or t.skillLineRank
    local maxRank = t.skillMaxRank or t.maxRank or t.maxSkillLevel or t.skillLineMaxRank
    local id = t.skillLineID or t.skillLineId or t.skillID or t.skillId or t.id
    local category = t.skillLineCategory or t.categoryID or t.categoryId or t.category
    local isAbandonable = t.isAbandonable
    if isAbandonable == nil then
      isAbandonable = t.canAbandon
    end
    return name, t.isHeader, tonumber(rank), tonumber(maxRank), id, category, isAbandonable
  end
  if type(first) ~= "string" then
    return nil
  end
  local _, isHeader, _, rank, _, _, maxRank, isAbandonable = first, ...
  return first, isHeader, tonumber(rank), tonumber(maxRank), nil, nil, isAbandonable
end

--- Reads skill lines through count() and info(i) into skills, by data name,
--- keeping only the lines Snapshot.skillKind keeps. Each kept line has its
--- kind. Returns how many lines it added. An erroring call ends the read.
function Snapshot.readSkillLines(skills, count, info)
  local ok, n = pcall(count)
  if not ok or type(n) ~= "number" then
    return 0
  end
  local added = 0
  for i = 1, n do
    local results = { pcall(info, i) }
    if not results[1] then
      break
    end
    local name, isHeader, rank, maxRank, id, category, isAbandonable =
      Snapshot.readSkillLine(unpack(results, 2, table.maxn(results)))
    if type(name) == "string" and name ~= "" and not isHeader then
      local kind = Snapshot.skillKind(name, id, category, isAbandonable)
      local key = Snapshot.dataName(name, id)
      if kind and not skills[key] then
        skills[key] = { rank = rank or 0, max = maxRank or 0, kind = kind }
        added = added + 1
      end
    end
  end
  return added
end

local function skillLines()
  local skills = {}
  local api = C_SkillInfo
  local added = 0
  if api and api.GetNumSkillLines and api.GetSkillLineInfo then
    added = Snapshot.readSkillLines(skills, api.GetNumSkillLines, api.GetSkillLineInfo)
  end
  if added == 0 and GetNumSkillLines and GetSkillLineInfo then
    Snapshot.readSkillLines(skills, GetNumSkillLines, GetSkillLineInfo)
  end
  if GetProfessions and GetProfessionInfo then
    pcall(function()
      for _, index in pairs({ GetProfessions() }) do
        if index then
          local name, _, rank, maxRank = GetProfessionInfo(index)
          if name and not skills[name] then
            skills[name] = { rank = rank or 0, max = maxRank or 0, kind = Snapshot.skillKind(name) or "profession" }
          end
        end
      end
    end)
  end
  return skills
end

-- The level from PLAYER_LEVEL_UP: UnitLevel can still give the old level
-- while that event is handled, so Snoozed Goals and level gates would wake
-- one refresh late.
local notedLevel = 0

function Snapshot.noteLevel(level)
  level = tonumber(level)
  if level and level > notedLevel then
    notedLevel = level
  end
end

-- Item and quest reads use the C_ namespaces where the client has them, else
-- the older globals of the same meaning.
local function itemCount(itemId, includeBank)
  if C_Item and C_Item.GetItemCount then
    return C_Item.GetItemCount(itemId, includeBank) or 0
  end
  return GetItemCount and GetItemCount(itemId, includeBank) or 0
end

local function questFlaggedCompleted(questId)
  if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
    return C_QuestLog.IsQuestFlaggedCompleted(questId)
  end
  return IsQuestFlaggedCompleted and IsQuestFlaggedCompleted(questId) or false
end

local function questInLog(questId)
  local index
  if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
    index = C_QuestLog.GetLogIndexForQuestID(questId)
  elseif GetQuestLogIndexByID then
    index = GetQuestLogIndexByID(questId)
  end
  return index ~= nil and index > 0
end

local function spellKnown(spellId)
  if IsPlayerSpell then
    return IsPlayerSpell(spellId)
  end
  return IsSpellKnown and IsSpellKnown(spellId) or false
end

--- Bank counts of the watched items, read while the bank is open: the count
--- with the bank minus the count in bags. Stored per character by the caller.
function Snapshot.bankCounts(watched)
  local bank = {}
  for itemId in pairs(watched.items) do
    local total = itemCount(itemId, true)
    local bags = itemCount(itemId, false)
    if total > bags then
      bank[itemId] = total - bags
    end
  end
  return bank
end

--- bankCache is the per-character cached bank counts from the last bank visit.
function Snapshot.build(watched, bankCache)
  local _, class = UnitClass("player")
  -- The race file token ("Scourge" for Undead), which curated race gates use.
  local _, race = UnitRace("player")
  local snapshot = {
    class = class,
    race = race,
    faction = UnitFactionGroup("player"),
    level = math.max(UnitLevel("player") or 0, notedLevel),
    zone = GetRealZoneText(),
    completedQuests = {},
    questLog = {},
    items = {},
    bank = bankCache or {},
    skills = skillLines(),
    spells = {},
  }
  for questId in pairs(watched.quests) do
    if turnedIn[questId] or questFlaggedCompleted(questId) then
      snapshot.completedQuests[questId] = true
    end
    if questInLog(questId) then
      snapshot.questLog[questId] = true
    end
  end
  for itemId in pairs(watched.items) do
    -- Bags only; the bank comes from the cache.
    snapshot.items[itemId] = itemCount(itemId, false)
  end
  for spellId in pairs(watched.spells) do
    if spellKnown(spellId) then
      snapshot.spells[spellId] = true
    end
  end
  return snapshot
end
