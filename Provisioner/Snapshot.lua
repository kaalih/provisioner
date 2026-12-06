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
-- skipped. Uses GetSkillLineInfo (Classic API) and, if the client has them,
-- GetProfessions/GetProfessionInfo (retail API) as well; which one Forever's
-- client has still needs an in-game check.
local function skillLines()
  local skills = {}
  if GetNumSkillLines and GetSkillLineInfo then
    for i = 1, GetNumSkillLines() do
      local name, isHeader, _, rank, _, _, maxRank = GetSkillLineInfo(i)
      if name and not isHeader then
        skills[name] = { rank = rank or 0, max = maxRank or 0 }
      end
    end
  end
  if GetProfessions and GetProfessionInfo then
    for _, index in pairs({ GetProfessions() }) do
      if index then
        local name, _, rank, maxRank = GetProfessionInfo(index)
        if name and not skills[name] then
          skills[name] = { rank = rank or 0, max = maxRank or 0 }
        end
      end
    end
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
  local snapshot = {
    class = class,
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
