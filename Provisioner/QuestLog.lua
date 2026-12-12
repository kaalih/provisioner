-- Game layer: clicking a quest row. A quest in the log opens the quest log
-- on it; a quest not picked up yet sets a waypoint at its giver instead,
-- since the classic quest log can only show quests the character has.
-- Callers check combat lockdown first.

local _, ns = ...

local QuestLog = {}
ns.QuestLog = QuestLog

local function say(text)
  print("|cffffd100Provisioner:|r " .. text)
end

-- The quest log line of a quest, or nil. Quests under collapsed headers have
-- no line, so headers are expanded once when the quest isn't found.
local function logIndexFor(questId)
  local function scan()
    for index = 1, (GetNumQuestLogEntries and GetNumQuestLogEntries() or 0) do
      local _, _, _, isHeader, _, _, _, id = GetQuestLogTitle(index)
      if not isHeader and id == questId then
        return index
      end
    end
    return nil
  end
  local index = scan()
  if not index and ExpandQuestHeader then
    ExpandQuestHeader(0)
    index = scan()
  end
  return index
end

-- Whether the quest is in the log right now (the row may be a moment old).
function QuestLog.has(questId)
  if not questId then
    return false
  end
  if C_QuestLog and C_QuestLog.IsOnQuest then
    local ok, on = pcall(C_QuestLog.IsOnQuest, questId)
    if ok and on ~= nil then
      return on and true or false
    end
  end
  return logIndexFor(questId) ~= nil
end

-- Opens the classic quest log on a line: show it, scroll the line into view
-- and select it.
local function openClassic(index)
  if not QuestLogFrame:IsShown() then
    ShowUIPanel(QuestLogFrame)
  end
  local scrollBar = QuestLogListScrollFrameScrollBar
  local displayed = QUESTS_DISPLAYED or 6
  local height = QUESTLOG_QUEST_HEIGHT or 16
  if scrollBar and FauxScrollFrame_GetOffset then
    local offset = FauxScrollFrame_GetOffset(QuestLogListScrollFrame)
    if index <= offset or index > offset + displayed then
      scrollBar:SetValue(math.max(0, index - 1) * height)
    end
  end
  QuestLog_SetSelection(index)
  if QuestLog_Update then
    QuestLog_Update()
  end
  return true
end

--- Opens the quest log on questId. Returns true when it did.
function QuestLog.open(questId)
  -- Later clients' map-and-quest-log, should Forever have it.
  if QuestMapFrame_OpenToQuestDetails then
    local ok = pcall(QuestMapFrame_OpenToQuestDetails, questId)
    if ok then
      return true
    end
  end
  if not (QuestLogFrame and QuestLog_SetSelection and GetQuestLogTitle) then
    return false
  end
  local index = logIndexFor(questId)
  if not index then
    return false
  end
  return openClassic(index)
end

--- What clicking a row about a quest does. row has kind, logQuest, name,
--- and waypoint (a located Source) or sources.
function QuestLog.click(row)
  if not row or not row.logQuest then
    return
  end
  if QuestLog.has(row.logQuest) and QuestLog.open(row.logQuest) then
    return
  end
  if row.kind ~= "quest" then
    say("The quest " .. (row.name or "this item") .. " is for isn't in your quest log.")
    return
  end
  local name = row.name or "this quest"
  if row.waypoint then
    say(name .. " isn't in your quest log yet.")
    ns.Waypoint.set(row.waypoint, row.waypoint.npc or name)
  else
    local source = row.sources and row.sources[1]
    local where = source and (source.type == "drop" and (source.note or "a drop") or ((source.npc and source.npc .. ", " or "") .. (source.zone or ""))) or "unknown"
    say(name .. " isn't in your quest log yet. It starts at " .. where .. ".")
  end
end

--- The tooltip lines for hovering a quest row.
function QuestLog.addTooltip(row)
  if not row or not row.logQuest then
    return
  end
  if QuestLog.has(row.logQuest) then
    GameTooltip:AddLine("Click to open it in your quest log.", 0.25, 1, 0.25, true)
  elseif row.kind ~= "quest" then
    return
  elseif row.waypoint then
    GameTooltip:AddLine("Not in your quest log yet. Click for a waypoint to the quest giver.", 1, 0.82, 0, true)
  else
    GameTooltip:AddLine("Not in your quest log yet.", 1, 0.82, 0, true)
  end
end
