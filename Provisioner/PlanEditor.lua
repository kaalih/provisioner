-- Game layer: the Plan editor. Lists every Goal from Core.plan grouped by
-- Professions, Class, Dungeons, Riding and Weapon skills, marks suggested and
-- changed Goals, and lets the player set each Goal's status or reset to
-- suggested. Never touched in combat (see Provisioner.lua).

local _, ns = ...

local PlanEditor = {}
ns.PlanEditor = PlanEditor

local WIDTH = 420
local PADDING = 12
local HEADER_HEIGHT = 22
local ROW_HEIGHT = 24
local TOP_OFFSET = 32
local STATUS_WIDTH = 90
local LEVEL_WIDTH = 34

local GREEN, YELLOW, GREY = "|cff40ff40", "|cffffd100", "|cffa0a0a0"
local NEXT_STATUS = { Tracked = "Snoozed", Snoozed = "Untracked", Untracked = "Tracked" }
local SNOOZE_LEVELS = 5

local frame
local headers, rows, professionRows = {}, {}, {}

-- One line per profession the data knows and the character hasn't learned,
-- with a button to add or remove it as a Planned profession.
local function professionRow(index)
  local line = professionRows[index]
  if not line then
    line = CreateFrame("Frame", nil, frame.content)
    line:SetSize(WIDTH - 2 * PADDING - 30, ROW_HEIGHT)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetPoint("LEFT")
    line.toggle = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
    line.toggle:SetSize(STATUS_WIDTH, 20)
    line.toggle:SetPoint("RIGHT", -LEVEL_WIDTH - 4, 0)
    line.toggle:SetScript("OnClick", function(self)
      ns.setPlannedProfession(self.profession.name, not self.profession.planned)
    end)
    professionRows[index] = line
  end
  return line
end

local function header(index)
  local text = headers[index]
  if not text then
    text = frame.content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    headers[index] = text
  end
  return text
end

local function row(index)
  local line = rows[index]
  if not line then
    line = CreateFrame("Frame", nil, frame.content)
    line:SetSize(WIDTH - 2 * PADDING - 30, ROW_HEIGHT)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetPoint("LEFT")
    line.text:SetJustifyH("LEFT")
    line.text:SetWidth(WIDTH - 2 * PADDING - 30 - STATUS_WIDTH - LEVEL_WIDTH - 8)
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
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText("Goal status")
      GameTooltip:AddLine("Click to cycle Tracked, Snoozed and Untracked. A Snoozed Goal comes back at the level beside it.", 1, 1, 1, true)
      GameTooltip:Show()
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
    rows[index] = line
  end
  return line
end

local function create()
  frame = CreateFrame("Frame", "ProvisionerPlanEditorFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(WIDTH, 480)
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

  frame.scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
  frame.scroll:SetPoint("TOPLEFT", PADDING, -TOP_OFFSET)
  frame.scroll:SetPoint("BOTTOMRIGHT", -PADDING - 22, 40)
  frame.content = CreateFrame("Frame", nil, frame.scroll)
  frame.content:SetSize(WIDTH - 2 * PADDING - 22, 1)
  frame.scroll:SetScrollChild(frame.content)

  frame.reset = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.reset:SetSize(140, 22)
  frame.reset:SetPoint("BOTTOMLEFT", PADDING, 10)
  frame.reset:SetText("Reset to suggested")
  frame.reset:SetScript("OnClick", function()
    ns.resetPlan()
  end)
  frame.legend = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  frame.legend:SetPoint("BOTTOMRIGHT", -PADDING, 16)
  frame.legend:SetText("S = suggested, * = changed by you")

  frame:Hide()
  tinsert(UISpecialFrames, "ProvisionerPlanEditorFrame")
end

function PlanEditor.isShown()
  return frame ~= nil and frame:IsShown()
end

function PlanEditor.hide()
  if frame then
    frame:Hide()
  end
end

local function statusText(entry)
  if entry.status == "Tracked" then
    return GREEN .. "Tracked|r"
  elseif entry.status == "Snoozed" then
    return YELLOW .. "Snoozed|r"
  end
  return GREY .. "Untracked|r"
end

--- Draws the editor. plan is Core.plan's answer; groups is Core.GROUPS;
--- professions is Core.professions's answer. Callers check combat lockdown
--- first.
function PlanEditor.render(plan, groups, professions)
  if not frame then
    create()
  end
  for _, text in ipairs(headers) do
    text:Hide()
  end
  for _, line in ipairs(rows) do
    line:Hide()
  end
  for _, line in ipairs(professionRows) do
    line:Hide()
  end

  local y = 0
  local headerIndex, rowIndex = 0, 0

  local professionIndex = 0
  for _, profession in ipairs(professions or {}) do
    if not profession.learned then
      if professionIndex == 0 then
        headerIndex = headerIndex + 1
        local text = header(headerIndex)
        text:SetText("Planned professions")
        text:ClearAllPoints()
        text:SetPoint("TOPLEFT", 0, y - 4)
        text:Show()
        y = y - HEADER_HEIGHT
      end
      professionIndex = professionIndex + 1
      local line = professionRow(professionIndex)
      line.text:SetText(profession.name .. (profession.planned and " " .. GREEN .. "(planned)|r" or ""))
      line.toggle.profession = profession
      line.toggle:SetText(profession.planned and "Unplan" or "Plan")
      line:ClearAllPoints()
      line:SetPoint("TOPLEFT", 8, y)
      line:Show()
      y = y - ROW_HEIGHT
    end
  end
  for _, group in ipairs(groups) do
    local first = true
    for _, entry in ipairs(plan) do
      if entry.group == group then
        if first then
          first = false
          headerIndex = headerIndex + 1
          local text = header(headerIndex)
          text:SetText(group)
          text:ClearAllPoints()
          text:SetPoint("TOPLEFT", 0, y - 4)
          text:Show()
          y = y - HEADER_HEIGHT
        end
        rowIndex = rowIndex + 1
        local line = row(rowIndex)
        local marks = (entry.planned and " " .. GREEN .. "planned|r" or "") .. (entry.suggested and " " .. GREY .. "S|r" or "") .. (entry.changed and " " .. YELLOW .. "*|r" or "")
        line.text:SetText(entry.name .. marks)
        line.status.entry = entry
        line.status:SetText(statusText(entry))
        line.level.entry = entry
        if entry.status == "Snoozed" then
          line.level:SetText(tostring(entry.snoozeLevel or ""))
          line.level:Show()
        else
          line.level:Hide()
        end
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", 8, y)
        line:Show()
        y = y - ROW_HEIGHT
      end
    end
  end
  frame.content:SetHeight(math.max(1, -y))
  frame:Show()
end
