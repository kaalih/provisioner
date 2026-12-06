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

--- One skill line's info, as a table or Classic-style multiple returns
--- (skillName, isHeader, isExpanded, skillRank, numTempPoints,
--- skillModifier, skillMaxRank, ...), read as name, isHeader, rank, maxRank.
--- Plain Lua, so it is tested outside the client.
function Snapshot.readSkillLine(first, ...)
  if type(first) == "table" then
    local t = first
    local name = t.skillName or t.name or t.skillLineName
    local rank = t.skillRank or t.rank or t.skillLevel or t.skillLineRank
    local maxRank = t.skillMaxRank or t.maxRank or t.maxSkillLevel or t.skillLineMaxRank
    return name, t.isHeader, tonumber(rank), tonumber(maxRank)
  end
  if type(first) ~= "string" then
    return nil
  end
  local _, isHeader, _, rank, _, _, maxRank = first, ...
  return first, isHeader, tonumber(rank), tonumber(maxRank)
end

--- Reads skill lines through count() and info(i) into skills, by name.
--- Returns how many lines it added. An erroring call ends the read.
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
    local name, isHeader, rank, maxRank = Snapshot.readSkillLine(unpack(results, 2, table.maxn(results)))
    if type(name) == "string" and name ~= "" and not isHeader and not skills[name] then
      skills[name] = { rank = rank or 0, max = maxRank or 0 }
      added = added + 1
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
            skills[name] = { rank = rank or 0, max = maxRank or 0 }
          end
        end
      end
    end)
  end
  return skills
end

local function spellKnown(spellId)
  if IsPlayerSpell then
    return IsPlayerSpell(spellId)
  end
  return IsSpellKnown(spellId)
end

--- Bank counts of the watched items, read while the bank is open: the count
--- with the bank minus the count in bags. Stored per character by the caller.
function Snapshot.bankCounts(watched)
  local bank = {}
  for itemId in pairs(watched.items) do
    local total = C_Item.GetItemCount(itemId, true) or 0
    local bags = C_Item.GetItemCount(itemId, false) or 0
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
    level = UnitLevel("player"),
    zone = GetRealZoneText(),
    completedQuests = {},
    questLog = {},
    items = {},
    bank = bankCache or {},
    skills = skillLines(),
    spells = {},
  }
  for questId in pairs(watched.quests) do
    if turnedIn[questId] or C_QuestLog.IsQuestFlaggedCompleted(questId) then
      snapshot.completedQuests[questId] = true
    end
    local logIndex = C_QuestLog.GetLogIndexForQuestID(questId)
    if logIndex and logIndex > 0 then
      snapshot.questLog[questId] = true
    end
  end
  for itemId in pairs(watched.items) do
    -- Bags only; the bank comes from the cache.
    snapshot.items[itemId] = C_Item.GetItemCount(itemId, false) or 0
  end
  for spellId in pairs(watched.spells) do
    if spellKnown(spellId) then
      snapshot.spells[spellId] = true
    end
  end
  return snapshot
end
