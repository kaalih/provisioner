-- Game layer: the Here widget. A compact on-screen list, styled like the
-- quest objective tracker, of what to do in the current zone: Goal headers
-- (click to collapse) with one objective line per Requirement and a pin icon
-- that sets a waypoint. Draws what Core.hereWidget returns. Callers check
-- combat lockdown first; nothing here runs in combat.

local _, ns = ...

local Widget = {}
ns.ZoneWidget = Widget

local WIDTH = 250
local TITLE_HEIGHT = 20
local HEADER_HEIGHT = 18
local PIN_SIZE = 14
local INDENT = PIN_SIZE + 6
local LINE_GAP = 3

local frame, db
local headers, objectives = {}, {}

local GREY = "|cffa0a0a0"

local function savePosition()
  local point, _, relativePoint, x, y = frame:GetPoint(1)
  db.widgetPoint = { point, relativePoint, x, y }
end

local function placeFrame()
  frame:ClearAllPoints()
  local p = db.widgetPoint
  if p and p[1] then
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
  else
    frame:SetPoint("TOPRIGHT", UIParent, "RIGHT", -80, 160)
  end
end

-- The pin icon: the modern map pin atlas when the client has it, else a map.
local function setPinIcon(texture)
  local ok = texture.SetAtlas and pcall(texture.SetAtlas, texture, "Waypoint-MapPin-Untracked")
  if not ok then
    texture:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
  end
end

local function header(index)
  local button = headers[index]
  if not button then
    button = CreateFrame("Button", nil, frame)
    button:SetSize(WIDTH, HEADER_HEIGHT)
    button.text = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    button.text:SetPoint("LEFT")
    button.text:SetJustifyH("LEFT")
    button.text:SetWidth(WIDTH)
    button:SetScript("OnClick", function(self)
      ns.toggleGoal(self.goalId)
    end)
    button:SetScript("OnEnter", function(self)
      self.text:SetTextColor(1, 1, 1)
    end)
    button:SetScript("OnLeave", function(self)
      self.text:SetTextColor(1, 0.82, 0)
    end)
    headers[index] = button
  end
  return button
end

-- An objective line. One about a quest is clickable: it opens the quest log
-- on the quest (see QuestLog.lua).
local function objective(index)
  local line = objectives[index]
  if not line then
    line = CreateFrame("Button", nil, frame)
    line:SetWidth(WIDTH)
    line:SetScript("OnClick", function(self)
      if not InCombatLockdown() then
        ns.QuestLog.click(self.entry)
      end
    end)
    line:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      GameTooltip:SetText(self.entry.name or "?")
      ns.QuestLog.addTooltip(self.entry)
      GameTooltip:Show()
    end)
    line:SetScript("OnLeave", GameTooltip_Hide)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetPoint("TOPLEFT", INDENT, 0)
    line.text:SetWidth(WIDTH - INDENT)
    line.text:SetJustifyH("LEFT")
    line.pin = CreateFrame("Button", nil, line)
    line.pin:SetSize(PIN_SIZE, PIN_SIZE)
    line.pin:SetPoint("TOPLEFT", 0, 1)
    line.pin.icon = line.pin:CreateTexture(nil, "ARTWORK")
    line.pin.icon:SetAllPoints()
    setPinIcon(line.pin.icon)
    line.pin:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    line.pin:SetScript("OnClick", function(self)
      if InCombatLockdown() then
        return
      end
      ns.Waypoint.set(self.source, self.title)
    end)
    line.pin:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_LEFT")
      GameTooltip:SetText("Set waypoint")
      GameTooltip:AddLine((self.source.npc or self.source.zone) .. ", " .. self.source.zone, 1, 1, 1, true)
      GameTooltip:Show()
    end)
    line.pin:SetScript("OnLeave", GameTooltip_Hide)
    objectives[index] = line
  end
  return line
end

local function create()
  frame = CreateFrame("Frame", "ProvisionerHereWidget", UIParent)
  frame:SetSize(WIDTH, TITLE_HEIGHT)
  frame:SetFrameStrata("LOW")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  placeFrame()

  -- The title bar: drag to move, click to fold the whole list.
  frame.title = CreateFrame("Button", nil, frame)
  frame.title:SetSize(WIDTH, TITLE_HEIGHT)
  frame.title:SetPoint("TOPLEFT")
  frame.title:RegisterForDrag("LeftButton")
  frame.title.text = frame.title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.title.text:SetPoint("LEFT")
  frame.title.text:SetJustifyH("LEFT")
  frame.title.text:SetWidth(WIDTH - 20)
  frame.title.fold = frame.title:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.title.fold:SetPoint("RIGHT", -2, 0)
  frame.title.line = frame.title:CreateTexture(nil, "BACKGROUND")
  frame.title.line:SetColorTexture(1, 0.82, 0, 0.35)
  frame.title.line:SetHeight(1)
  frame.title.line:SetPoint("BOTTOMLEFT")
  frame.title.line:SetPoint("BOTTOMRIGHT")
  frame.title:SetScript("OnDragStart", function()
    if not InCombatLockdown() then
      frame:StartMoving()
    end
  end)
  frame.title:SetScript("OnDragStop", function()
    frame:StopMovingOrSizing()
    savePosition()
  end)
  frame.title:SetScript("OnClick", function()
    ns.toggleWidgetFolded()
  end)
  frame.title:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Provisioner: Here")
    GameTooltip:AddLine("What to buy, pick up or train in this zone. Click to fold, drag to move. Click a Goal to collapse it.", 1, 1, 1, true)
    GameTooltip:Show()
  end)
  frame.title:SetScript("OnLeave", GameTooltip_Hide)
  frame:Hide()
end

--- Remembers the account-wide settings table, where the position is saved.
function Widget.setup(settings)
  db = settings
end

function Widget.hide()
  if frame then
    frame:Hide()
  end
end

--- Draws the widget from Core.hereWidget's answer. folded hides every line
--- but the title. An empty Here hides the widget.
function Widget.render(widget, folded)
  if widget.count == 0 then
    Widget.hide()
    return
  end
  if not frame then
    create()
  end
  frame.title.text:SetText("Provisioner: " .. (widget.zone or "?") .. GREY .. " (" .. widget.count .. ")|r")
  frame.title.fold:SetText(folded and "+" or "-")
  for _, button in ipairs(headers) do
    button:Hide()
  end
  for _, line in ipairs(objectives) do
    line:Hide()
  end

  local y = -TITLE_HEIGHT - 4
  if not folded then
    local headerIndex, objectiveIndex = 0, 0
    for _, entry in ipairs(widget.lines) do
      if entry.type == "goal" then
        headerIndex = headerIndex + 1
        local button = header(headerIndex)
        button.goalId = entry.goalId
        local text = entry.text
        if entry.collapsed then
          text = text .. GREY .. " (" .. entry.count .. ")|r"
        end
        button.text:SetText(text)
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", 0, y)
        button:Show()
        y = y - HEADER_HEIGHT
      else
        objectiveIndex = objectiveIndex + 1
        local line = objective(objectiveIndex)
        local text = "- " .. entry.text
        if entry.detail then
          text = text .. "\n" .. GREY .. "  " .. entry.detail .. "|r"
        end
        line.text:SetText(text)
        line.entry = { kind = entry.kind, logQuest = entry.logQuest, name = entry.name, waypoint = entry.pin, sources = entry.sources }
        line:EnableMouse(entry.logQuest ~= nil)
        if entry.pin then
          line.pin.source = entry.pin
          line.pin.title = entry.text
          line.pin:Show()
        else
          line.pin:Hide()
        end
        local height = math.max(PIN_SIZE, line.text:GetStringHeight())
        line:SetHeight(height)
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", 0, y)
        line:Show()
        y = y - height - LINE_GAP
      end
    end
  end
  frame:SetHeight(-y)
  frame:Show()
end
