-- Game layer: the Plan editor. A Blizzard-style window with one bottom tab
-- per Goal group (Core.planTabs's answer). Each Goal row shows its Goal
-- status, snooze level and suggested/changed marks, and expands to list its
-- next available Requirements with a pin for a waypoint. The Professions tab
-- also lists Planned professions. Never touched in combat (see
-- Provisioner.lua).

local _, ns = ...

local PlanEditor = {}
ns.PlanEditor = PlanEditor

local FRAME_NAME = "ProvisionerPlanEditorFrame"
local WIDTH, HEIGHT = 480, 520
local PADDING = 12
local CONTENT_WIDTH = WIDTH - 2 * PADDING - 26
local HEADER_HEIGHT = 22
local ROW_HEIGHT = 24
local DETAIL_HEIGHT = 30
local NOTE_HEIGHT = 16
local TOP_OFFSET = 30
local STATUS_WIDTH = 90
local LEVEL_WIDTH = 34
local PIN_SIZE = 20

local GREEN, YELLOW, GREY, WHITE = "|cff40ff40", "|cffffd100", "|cffa0a0a0", "|cffffffff"
local NEXT_STATUS = { Tracked = "Snoozed", Snoozed = "Untracked", Untracked = "Tracked" }
local SNOOZE_LEVELS = 5
local PLUS = "Interface\\Buttons\\UI-PlusButton-Up"
local MINUS = "Interface\\Buttons\\UI-MinusButton-Up"

local frame
local lastTabs
local selectedTab = 1
local expanded = {} -- Goal id -> true, for this session
local pool = { header = {}, goal = {}, detail = {}, note = {}, profession = {} }

local function tooltip(owner, title, text)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  GameTooltip:SetText(title)
  if text then
    GameTooltip:AddLine(text, 1, 1, 1, true)
  end
  GameTooltip:Show()
end

-- Takes the next free widget of a kind, creating it on first use.
local used = {}
local function take(kind, create)
  used[kind] = (used[kind] or 0) + 1
  local widget = pool[kind][used[kind]]
  if not widget then
    widget = create()
    pool[kind][used[kind]] = widget
  end
  return widget
end

local function newHeader()
  local text = frame.content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  text:SetJustifyH("LEFT")
  return text
end

local function newNote()
  local text = frame.content:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  text:SetJustifyH("LEFT")
  text:SetWidth(CONTENT_WIDTH - 40)
  return text
end

local function newProfession()
  local line = CreateFrame("Frame", nil, frame.content)
  line:SetSize(CONTENT_WIDTH - 8, ROW_HEIGHT)
  line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  line.text:SetPoint("LEFT")
  line.toggle = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
  line.toggle:SetSize(STATUS_WIDTH, 20)
  line.toggle:SetPoint("RIGHT", -LEVEL_WIDTH - 4, 0)
  line.toggle:SetScript("OnClick", function(self)
    ns.setPlannedProfession(self.profession.name, not self.profession.planned)
  end)
  line.toggle:SetScript("OnEnter", function(self)
    tooltip(self, "Planned profession", "Track this profession's Goals before you learn it. Its skill gates are skipped, so you can stock up early.")
  end)
  line.toggle:SetScript("OnLeave", GameTooltip_Hide)
  return line
end

local function newGoal()
  local line = CreateFrame("Button", nil, frame.content)
  line:SetSize(CONTENT_WIDTH, ROW_HEIGHT)
  line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
  line.expand = line:CreateTexture(nil, "ARTWORK")
  line.expand:SetSize(14, 14)
  line.expand:SetPoint("LEFT", 2, 0)
  line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  line.text:SetPoint("LEFT", line.expand, "RIGHT", 4, 0)
  line.text:SetJustifyH("LEFT")
  line.text:SetWidth(CONTENT_WIDTH - 22 - STATUS_WIDTH - LEVEL_WIDTH - 8)
  line:SetScript("OnClick", function(self)
    expanded[self.goalId] = not expanded[self.goalId] or nil
    PlanEditor.redraw()
  end)

  line.status = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
  line.status:SetSize(STATUS_WIDTH, 20)
  line.status:SetPoint("RIGHT", -LEVEL_WIDTH - 4, 0)
  line.status:SetScript("OnClick", function(self)
    local entry = self.entry
    local nextStatus = NEXT_STATUS[entry.status]
    local level
    if nextStatus == "Snoozed" then
      level = (UnitLevel("player") or 1) + SNOOZE_LEVELS
    end
    ns.setGoalStatus(entry.id, nextStatus, level)
  end)
  line.status:SetScript("OnEnter", function(self)
    tooltip(self, "Goal status", "Click to cycle Tracked, Snoozed and Untracked. A Snoozed Goal comes back at the level beside it.")
  end)
  line.status:SetScript("OnLeave", GameTooltip_Hide)

  line.level = CreateFrame("EditBox", nil, line, "InputBoxTemplate")
  line.level:SetSize(LEVEL_WIDTH - 6, 20)
  line.level:SetPoint("RIGHT")
  line.level:SetAutoFocus(false)
  line.level:SetNumeric(true)
  line.level:SetMaxLetters(2)
  line.level:SetScript("OnEnterPressed", function(self)
    local level = tonumber(self:GetText())
    if level and level > 0 then
      ns.setGoalStatus(self.entry.id, "Snoozed", level)
    end
    self:ClearFocus()
  end)
  line.level:SetScript("OnEscapePressed", function(self)
    self:ClearFocus()
  end)
  return line
end

-- The map pin button: the waypoint atlas where the client has it, else a
-- small "Go" button.
local function newPin(parent)
  local hasAtlas = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("Waypoint-MapPin-Untracked")
  local pin
  if hasAtlas then
    pin = CreateFrame("Button", nil, parent)
    pin:SetSize(PIN_SIZE, PIN_SIZE)
    pin:SetNormalAtlas("Waypoint-MapPin-Untracked")
    pin:SetHighlightAtlas("Waypoint-MapPin-Highlight", "ADD")
  else
    pin = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    pin:SetSize(30, 18)
    pin:SetText("Go")
  end
  pin:SetScript("OnClick", function(self)
    ns.Waypoint.set(self.source, self.title)
  end)
  pin:SetScript("OnEnter", function(self)
    tooltip(self, "Waypoint", (self.source.npc or self.source.zone) .. ", " .. self.source.zone)
  end)
  pin:SetScript("OnLeave", GameTooltip_Hide)
  return pin
end

-- A Requirement under an expanded Goal. One about a quest is clickable: it
-- opens the quest log on the quest (see QuestLog.lua).
local function newDetail()
  local line = CreateFrame("Button", nil, frame.content)
  line:SetSize(CONTENT_WIDTH - 24, DETAIL_HEIGHT)
  line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
  line:SetScript("OnClick", function(self)
    if not InCombatLockdown() then
      ns.QuestLog.click(self.row)
    end
  end)
  line:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.row.name or "?")
    if self.row.purpose then
      GameTooltip:AddLine(self.row.purpose, 1, 1, 1, true)
    end
    ns.QuestLog.addTooltip(self.row)
    GameTooltip:Show()
  end)
  line:SetScript("OnLeave", GameTooltip_Hide)
  line.pin = newPin(line)
  line.pin:SetPoint("TOPRIGHT", -LEVEL_WIDTH - 4, 0)
  line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  line.text:SetPoint("TOPLEFT")
  line.text:SetJustifyH("LEFT")
  line.text:SetWidth(CONTENT_WIDTH - 24 - LEVEL_WIDTH - PIN_SIZE - 16)
  line.where = line:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  line.where:SetPoint("TOPLEFT", line.text, "BOTTOMLEFT", 8, -2)
  line.where:SetJustifyH("LEFT")
  line.where:SetWidth(CONTENT_WIDTH - 24 - LEVEL_WIDTH - PIN_SIZE - 24)
  return line
end

local function statusText(entry)
  if entry.status == "Tracked" then
    return GREEN .. "Tracked|r"
  elseif entry.status == "Snoozed" then
    return YELLOW .. "Snoozed|r"
  end
  return GREY .. "Untracked|r"
end

local function levelText(entry)
  if not entry.levelMin then
    return ""
  end
  if entry.levelMax and entry.levelMax ~= entry.levelMin then
    return GREY .. entry.levelMin .. "-" .. entry.levelMax .. "|r "
  end
  return GREY .. entry.levelMin .. "|r "
end

-- Where a Requirement can be met: the first Source as "NPC, Zone", plus how
-- many more there are.
local function whereText(row)
  if row.active then
    return ns.Core.turnInText(row.turnIn)
  end
  local first = row.sources[1]
  if not first then
    return "No Source for your faction"
  end
  local text
  if first.type == "drop" then
    text = "Drop" .. (first.note and (": " .. first.note) or "")
  else
    text = (first.npc and (first.npc .. ", ") or "") .. (first.zone or "")
  end
  if #row.sources > 1 then
    text = text .. " (+" .. (#row.sources - 1) .. " more)"
  end
  return text
end

local function requirementText(row)
  local name = row.name or "?"
  if row.kind == "item" and row.quantity then
    name = row.quantity .. " " .. name
  end
  return (row.active and GREEN or YELLOW) .. (row.action or "") .. "|r " .. WHITE .. name .. "|r" .. GREY .. ns.Core.chainText(row) .. "|r"
end

local function place(widget, x, y)
  widget:ClearAllPoints()
  widget:SetPoint("TOPLEFT", frame.content, "TOPLEFT", x, y)
  widget:Show()
end

local function drawProfessions(professions, y)
  local any = false
  for _, profession in ipairs(professions or {}) do
    if not profession.learned then
      if not any then
        any = true
        local text = take("header", newHeader)
        text:SetText("Planned professions")
        place(text, 0, y - 4)
        y = y - HEADER_HEIGHT
      end
      local line = take("profession", newProfession)
      line.text:SetText(profession.name .. (profession.planned and " " .. GREEN .. "(planned)|r" or ""))
      line.toggle.profession = profession
      line.toggle:SetText(profession.planned and "Unplan" or "Plan")
      place(line, 8, y)
      y = y - ROW_HEIGHT
    end
  end
  if any then
    local text = take("header", newHeader)
    text:SetText("Goals")
    place(text, 0, y - 8)
    y = y - HEADER_HEIGHT - 4
  end
  return y
end

local function drawDetails(entry, y)
  for _, row in ipairs(entry.available) do
    local line = take("detail", newDetail)
    line.text:SetText(requirementText(row))
    line.where:SetText(whereText(row))
    line.row = row
    line:EnableMouse(row.logQuest ~= nil)
    if row.waypoint then
      line.pin.source = row.waypoint
      line.pin.title = row.waypoint.npc or row.name
      line.pin:Show()
    else
      line.pin:Hide()
    end
    place(line, 24, y)
    y = y - DETAIL_HEIGHT
  end
  local note
  if entry.later > 0 then
    note = (#entry.available == 0 and "Nothing available yet; " or "") .. entry.later .. " more open up later (a higher level or an earlier quest first)."
  elseif #entry.available == 0 then
    note = "Nothing left to do."
  end
  if note then
    local text = take("note", newNote)
    text:SetText(note)
    place(text, 24, y)
    y = y - NOTE_HEIGHT
  end
  return y - 4
end

local function drawGoal(entry, y)
  local line = take("goal", newGoal)
  line.goalId = entry.id
  line.expand:SetTexture(expanded[entry.id] and MINUS or PLUS)
  local marks = (entry.planned and " " .. GREEN .. "planned|r" or "")
    .. (entry.suggested and " " .. GREY .. "S|r" or "")
    .. (entry.changed and " " .. YELLOW .. "*|r" or "")
  line.text:SetText(levelText(entry) .. entry.name .. marks)
  line.status.entry = entry
  line.status:SetText(statusText(entry))
  line.level.entry = entry
  if entry.status == "Snoozed" then
    line.level:SetText(tostring(entry.snoozeLevel or ""))
    line.level:Show()
  else
    line.level:Hide()
  end
  place(line, 0, y)
  y = y - ROW_HEIGHT
  if expanded[entry.id] then
    y = drawDetails(entry, y)
  end
  return y
end

local function selectTab(index)
  selectedTab = index
  PanelTemplates_SetTab(frame, index)
  frame.scroll:SetVerticalScroll(0)
  PlanEditor.redraw()
end

local function createTab(index, group)
  local name = FRAME_NAME .. "Tab" .. index
  local ok, tab = pcall(CreateFrame, "Button", name, frame, "PanelTabButtonTemplate")
  if not ok then
    tab = CreateFrame("Button", name, frame, "CharacterFrameTabButtonTemplate")
  end
  tab:SetID(index)
  tab:SetText(group)
  if PanelTemplates_TabResize then
    PanelTemplates_TabResize(tab, 0)
  end
  if index == 1 then
    tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 8, 2)
  else
    tab:SetPoint("LEFT", frame.Tabs[index - 1], "RIGHT", -14, 0)
  end
  tab:SetScript("OnClick", function(self)
    if InCombatLockdown() then
      return
    end
    PlaySound(SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB or 841)
    selectTab(self:GetID())
  end)
  frame.Tabs[index] = tab
end

local function create(tabs)
  frame = CreateFrame("Frame", FRAME_NAME, UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetPoint("CENTER", 40, 0)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetClampedToScreen(true)
  frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.title:SetPoint("TOP", 0, -5)
  frame.title:SetText("Provisioner Plan")

  frame.scroll = CreateFrame("ScrollFrame", FRAME_NAME .. "Scroll", frame, "UIPanelScrollFrameTemplate")
  frame.scroll:SetPoint("TOPLEFT", PADDING, -TOP_OFFSET)
  frame.scroll:SetPoint("BOTTOMRIGHT", -PADDING - 22, 40)
  frame.content = CreateFrame("Frame", nil, frame.scroll)
  frame.content:SetSize(CONTENT_WIDTH, 1)
  frame.scroll:SetScrollChild(frame.content)

  frame.reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.reset:SetSize(140, 22)
  frame.reset:SetPoint("BOTTOMLEFT", PADDING, 10)
  frame.reset:SetText("Reset to suggested")
  frame.reset:SetScript("OnClick", function()
    ns.resetPlan()
  end)
  frame.reset:SetScript("OnEnter", function(self)
    tooltip(self, "Reset to suggested", "Every Goal on every tab follows the suggestion again. Planned professions and Requirements you marked done are kept.")
  end)
  frame.reset:SetScript("OnLeave", GameTooltip_Hide)
  frame.legend = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.legend:SetPoint("BOTTOMRIGHT", -PADDING, 16)
  frame.legend:SetText("Click a Goal to expand.  S = suggested, * = changed")

  frame.Tabs = {}
  for index, tab in ipairs(tabs) do
    createTab(index, tab.group)
  end
  PanelTemplates_SetNumTabs(frame, #tabs)
  PanelTemplates_SetTab(frame, selectedTab)

  frame:Hide()
  tinsert(UISpecialFrames, FRAME_NAME)
end

function PlanEditor.isShown()
  return frame ~= nil and frame:IsShown()
end

function PlanEditor.hide()
  if frame then
    frame:Hide()
  end
end

--- Redraws the selected tab from the last answer (expanding a Goal or
--- switching tabs needs no new answer). Callers check combat lockdown first.
function PlanEditor.redraw()
  if not frame or not lastTabs or InCombatLockdown() then
    return
  end
  for _, widgets in pairs(pool) do
    for _, widget in ipairs(widgets) do
      widget:Hide()
    end
  end
  used = {}
  local tab = lastTabs[selectedTab] or lastTabs[1]
  local y = 0
  if tab.professions then
    y = drawProfessions(tab.professions, y)
  end
  for _, entry in ipairs(tab.goals) do
    y = drawGoal(entry, y)
  end
  if #tab.goals == 0 then
    local text = take("note", newNote)
    text:SetText("No Goals in this group yet.")
    place(text, 0, y - 4)
    y = y - NOTE_HEIGHT
  end
  frame.content:SetHeight(math.max(1, -y))
end

--- Draws the editor. tabs is Core.planTabs's answer. Callers check combat
--- lockdown first.
function PlanEditor.render(tabs)
  lastTabs = tabs
  if not frame then
    create(tabs)
  end
  PlanEditor.redraw()
  frame:Show()
end
