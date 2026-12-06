-- Game layer: the tracker window. Draws what Core.tracker returns, grouped by
-- Goal with collapsible groups. Never touched in combat (see Provisioner.lua).

local _, ns = ...

local Tracker = {}
ns.Tracker = Tracker

local WIDTH = 420
local PADDING = 12
local HEADER_HEIGHT = 20
local ROW_HEIGHT = 32
local TOP_OFFSET = 32

local frame
local headers, rows = {}, {}

local GREEN, YELLOW, GREY = "|cff40ff40", "|cffffd100", "|cffa0a0a0"

local function sourceText(sources)
  local parts = {}
  for _, source in ipairs(sources) do
    if source.type == "vendor" or source.type == "trainer" then
      if source.npc then
        parts[#parts + 1] = source.zone .. " (" .. source.npc .. ")"
      else
        parts[#parts + 1] = source.zone
      end
    elseif source.type == "drop" then
      parts[#parts + 1] = "drop: " .. (source.note or "?")
    end
  end
  return table.concat(parts, ", ")
end

local function rowText(row)
  local first
  if row.phase == "Held" then
    first = GREEN .. "Held|r " .. row.quantity .. " " .. row.itemName .. GREY .. " (have " .. row.have .. ")|r"
  else
    first = YELLOW .. (row.action or "Get") .. "|r " .. row.quantity .. " " .. (row.itemName or "?") .. GREY .. " (have " .. (row.have or 0) .. ")|r"
  end
  local second = GREY .. "for " .. row.goalName .. " | " .. sourceText(row.sources) .. "|r"
  return first .. "\n" .. second
end

local function header(index)
  local button = headers[index]
  if not button then
    button = CreateFrame("Button", nil, frame)
    button:SetSize(WIDTH - 2 * PADDING, HEADER_HEIGHT)
    button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    button.text:SetPoint("LEFT")
    button:SetScript("OnClick", function(self)
      ns.toggleGoal(self.goalId)
    end)
    headers[index] = button
  end
  return button
end

local function row(index)
  local text = rows[index]
  if not text then
    text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetJustifyH("LEFT")
    text:SetWidth(WIDTH - 2 * PADDING - 12)
    rows[index] = text
  end
  return text
end

local function create()
  frame = CreateFrame("Frame", "ProvisionerTrackerFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(WIDTH, 120)
  frame:SetPoint("CENTER")
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  frame:SetClampedToScreen(true)
  frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  frame.title:SetPoint("TOP", 0, -5)
  frame.title:SetText("Provisioner")
  frame.empty = frame:CreateFontString(nil, "OVERLAY", "GameFontDisable")
  frame.empty:SetPoint("TOPLEFT", PADDING, -TOP_OFFSET)
  frame.empty:SetText("Nothing to do: every tracked Goal is reached.")
  frame:Hide()
  tinsert(UISpecialFrames, "ProvisionerTrackerFrame")
end

function Tracker.isShown()
  return frame ~= nil and frame:IsShown()
end

function Tracker.hide()
  if frame then
    frame:Hide()
  end
end

--- Draws the tracker. goals is Core.tracker's answer; collapsed maps goal ids
--- to true for collapsed groups. Callers check combat lockdown first.
function Tracker.render(goals, collapsed)
  if not frame then
    create()
  end
  for _, button in ipairs(headers) do
    button:Hide()
  end
  for _, text in ipairs(rows) do
    text:Hide()
  end

  local y = -TOP_OFFSET
  local rowIndex = 0
  for goalIndex, goal in ipairs(goals) do
    local button = header(goalIndex)
    button.goalId = goal.id
    local marker = collapsed[goal.id] and "[+] " or "[-] "
    button.text:SetText(marker .. goal.name .. " (" .. #goal.requirements .. ")")
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", PADDING, y)
    button:Show()
    y = y - HEADER_HEIGHT
    if not collapsed[goal.id] then
      for _, requirement in ipairs(goal.requirements) do
        rowIndex = rowIndex + 1
        local text = row(rowIndex)
        text:SetText(rowText(requirement))
        text:ClearAllPoints()
        text:SetPoint("TOPLEFT", PADDING + 12, y)
        text:Show()
        y = y - ROW_HEIGHT
      end
    end
  end

  if #goals == 0 then
    frame.empty:Show()
    y = y - HEADER_HEIGHT
  else
    frame.empty:Hide()
  end
  frame:SetHeight(-y + PADDING)
  frame:Show()
end
