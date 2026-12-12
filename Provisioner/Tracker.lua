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
-- The window grows with its rows up to this height, then scrolls.
local MAX_HEIGHT = 520
local SCROLLBAR = 22
local CONTENT_WIDTH = WIDTH - 2 * PADDING - SCROLLBAR

local frame
local headers, rows = {}, {}

local GREEN, YELLOW, GREY = "|cff40ff40", "|cffffd100", "|cffa0a0a0"

local function sourceText(sources)
  local parts = {}
  for _, source in ipairs(sources) do
    if source.type == "vendor" or source.type == "trainer" or source.type == "questgiver" then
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
  if row.phase == "Active" then
    first = GREEN .. "Active|r " .. (row.name or "?") .. GREY .. " (in your quest log)|r"
  elseif row.kind ~= "item" then
    first = YELLOW .. (row.action or "Do") .. "|r " .. (row.name or "?")
  elseif row.phase == "Held" then
    first = GREEN .. "Held|r " .. row.quantity .. " " .. (row.name or "?") .. GREY .. " (have " .. row.have .. ", keep them)|r"
  else
    first = YELLOW .. (row.action or "Get") .. "|r " .. row.quantity .. " " .. (row.name or "?") .. GREY .. " (have " .. (row.have or 0) .. ")|r"
  end
  local chain = ns.Core.chainText(row)
  if chain ~= "" then
    first = first .. GREY .. chain .. "|r"
  end
  if row.planned then
    first = first .. " " .. GREEN .. "(planned)|r"
  end
  local where
  if row.phase == "Active" then
    where = ns.Core.turnInText(row.turnIn)
  else
    where = sourceText(row.sources)
  end
  local second = GREY .. "for " .. row.goalName .. " | " .. where .. "|r"
  return first .. "\n" .. second
end

local function header(index)
  local button = headers[index]
  if not button then
    button = CreateFrame("Button", nil, frame.content)
    button:SetSize(CONTENT_WIDTH, HEADER_HEIGHT)
    button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    button.text:SetPoint("LEFT")
    button:SetScript("OnClick", function(self)
      ns.toggleGoal(self.goalId)
    end)
    headers[index] = button
  end
  return button
end

local DONE_BUTTON_WIDTH = 40
local GO_BUTTON_WIDTH = 30

-- A row is the text and a "Done" button that marks the Requirement done by
-- hand, for things Provisioner can't see. A row about a quest is clickable:
-- it opens the quest log on the quest (see QuestLog.lua).
local function row(index)
  local line = rows[index]
  if not line then
    line = CreateFrame("Button", nil, frame.content)
    line:SetSize(CONTENT_WIDTH - 12, ROW_HEIGHT)
    line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    line:SetScript("OnClick", function(self)
      if not InCombatLockdown() then
        ns.QuestLog.click(self.requirement)
      end
    end)
    line:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(self.requirement.name or "?")
      if self.requirement.purpose then
        GameTooltip:AddLine(self.requirement.purpose, 1, 1, 1, true)
      end
      ns.QuestLog.addTooltip(self.requirement)
      GameTooltip:Show()
    end)
    line:SetScript("OnLeave", GameTooltip_Hide)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetJustifyH("LEFT")
    line.text:SetPoint("TOPLEFT")
    line.text:SetWidth(CONTENT_WIDTH - 12 - DONE_BUTTON_WIDTH - GO_BUTTON_WIDTH - 8)
    line.go = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
    line.go:SetSize(GO_BUTTON_WIDTH, 18)
    line.go:SetPoint("TOPRIGHT", -DONE_BUTTON_WIDTH - 4, 0)
    line.go:SetText("Go")
    line.go:SetScript("OnClick", function(self)
      ns.Waypoint.set(self.source, self.title)
    end)
    line.go:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText("Waypoint")
      GameTooltip:AddLine((self.source.npc or self.source.zone) .. ", " .. self.source.zone, 1, 1, 1, true)
      GameTooltip:Show()
    end)
    line.go:SetScript("OnLeave", GameTooltip_Hide)
    line.done = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
    line.done:SetSize(DONE_BUTTON_WIDTH, 18)
    line.done:SetPoint("TOPRIGHT")
    line.done:SetText("Done")
    line.done:SetScript("OnClick", function(self)
      ns.markDone(self.requirementId)
    end)
    line.done:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText("Mark done")
      GameTooltip:AddLine("For something Provisioner can't see. /prov undone brings marked rows back.", 1, 1, 1, true)
      GameTooltip:Show()
    end)
    line.done:SetScript("OnLeave", GameTooltip_Hide)
    rows[index] = line
  end
  return line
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
  frame.scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
  frame.scroll:SetPoint("TOPLEFT", PADDING, -TOP_OFFSET)
  frame.scroll:SetPoint("BOTTOMRIGHT", -PADDING - SCROLLBAR, PADDING)
  frame.content = CreateFrame("Frame", nil, frame.scroll)
  frame.content:SetSize(CONTENT_WIDTH, 1)
  frame.scroll:SetScrollChild(frame.content)
  frame.empty = frame.content:CreateFontString(nil, "OVERLAY", "GameFontDisable")
  frame.empty:SetPoint("TOPLEFT", 0, 0)
  frame.empty:SetText("Nothing to do: every tracked Goal is reached.")
  frame.here = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  frame.here:SetSize(80, 18)
  frame.here:SetPoint("TOPLEFT", 8, -4)
  frame.here:SetFrameLevel(frame:GetFrameLevel() + 5)
  frame.here:SetScript("OnClick", function()
    ns.toggleHere()
  end)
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

--- Draws the tracker. goals is Core.tracker's answer (or Core.here's when
--- the Here filter is on); collapsed maps goal ids to true for collapsed
--- groups; view is { here = bool, zone = name }. Callers check combat
--- lockdown first.
function Tracker.render(goals, collapsed, view)
  if not frame then
    create()
  end
  view = view or {}
  frame.here:SetText(view.here and "Here: on" or "Here: off")
  if view.here then
    frame.title:SetText("Provisioner: " .. (view.zone or "?"))
    frame.empty:SetText("Nothing to do here.")
  else
    frame.title:SetText("Provisioner")
    frame.empty:SetText("Nothing to do: every tracked Goal is reached.")
  end
  for _, button in ipairs(headers) do
    button:Hide()
  end
  for _, line in ipairs(rows) do
    line:Hide()
  end

  local y = 0
  local rowIndex = 0
  for goalIndex, goal in ipairs(goals) do
    local button = header(goalIndex)
    button.goalId = goal.id
    local marker = collapsed[goal.id] and "[+] " or "[-] "
    button.text:SetText(marker .. goal.name .. " (" .. #goal.requirements .. ")")
    button:ClearAllPoints()
    button:SetPoint("TOPLEFT", 0, y)
    button:Show()
    y = y - HEADER_HEIGHT
    if not collapsed[goal.id] then
      for _, requirement in ipairs(goal.requirements) do
        rowIndex = rowIndex + 1
        local line = row(rowIndex)
        line.text:SetText(rowText(requirement))
        line.done.requirementId = requirement.requirementId
        line.requirement = requirement
        line:EnableMouse(requirement.logQuest ~= nil)
        if requirement.waypoint then
          line.go.source = requirement.waypoint
          line.go.title = (requirement.name or "") .. " (" .. requirement.goalName .. ")"
          line.go:Show()
        else
          line.go:Hide()
        end
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", 12, y)
        line:Show()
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
  frame.content:SetHeight(math.max(1, -y))
  frame:SetHeight(math.min(MAX_HEIGHT, -y + TOP_OFFSET + PADDING))
  frame:Show()
  -- A shorter list than before must not leave the view scrolled past its end.
  frame.scroll:UpdateScrollChildRect()
  local range = frame.scroll:GetVerticalScrollRange()
  if frame.scroll:GetVerticalScroll() > range then
    frame.scroll:SetVerticalScroll(range)
  end
end
