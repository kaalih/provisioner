-- Game layer: builds the character snapshot the core reads. Only the item and
-- quest ids the curated data mentions are queried.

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

function Snapshot.build(watched)
  local _, class = UnitClass("player")
  local snapshot = {
    class = class,
    faction = UnitFactionGroup("player"),
    level = UnitLevel("player"),
    zone = GetRealZoneText(),
    completedQuests = {},
    questLog = {},
    items = {},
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
    -- Bags only; the bank cache comes in a later ticket.
    snapshot.items[itemId] = C_Item.GetItemCount(itemId, false) or 0
  end
  return snapshot
end
