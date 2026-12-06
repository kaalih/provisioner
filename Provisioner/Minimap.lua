-- Game layer: the minimap button. Left-click opens the tracker, right-click
-- the Plan editor; drag it around the minimap's edge. It can be hidden from
-- the Settings panel or with /prov minimap. Nothing changes in combat.
--
-- Settings (account-wide, ProvisionerDB.minimap):
--   hide  = true | false
--   angle = degrees around the minimap, 0 = right, counter-clockwise
--
-- The position math and the defaults are plain Lua (no WoW API) so they load
-- and test outside the client; the button is made in Minimap.setup.

local _, ns = ...

local Minimap = {}
ns.Minimap = Minimap

local DEFAULT_ANGLE = 225
-- How far the button's center sits outside the minimap's edge.
local RIM = 10
-- Used when the minimap's size can't be read (and by the tests).
local RADIUS = 80

--- Fills in missing minimap settings on the account-wide table and returns them.
function Minimap.settings(db)
  local s = db.minimap
  if type(s) ~= "table" then
    s = {}
    db.minimap = s
  end
  if type(s.hide) ~= "boolean" then
    s.hide = false
  end
  if type(s.angle) ~= "number" then
    s.angle = DEFAULT_ANGLE
  end
  return s
end

--- The button's offset from the minimap's center for an angle in degrees.
function Minimap.offset(angle, radius)
  local r = math.rad(angle)
  radius = radius or RADIUS
  return math.cos(r) * radius, math.sin(r) * radius
end

--- The angle in degrees [0, 360) of a point seen from a center.
function Minimap.angleTo(cx, cy, px, py)
  local a = math.deg(math.atan2(py - cy, px - cx))
  if a < 0 then
    a = a + 360
  end
  return a
end

local button, settings, handlers

local function place()
  local width = _G.Minimap:GetWidth()
  local radius = (width and width > 0) and (width / 2 + RIM) or RADIUS
  local x, y = Minimap.offset(settings.angle, radius)
  button:ClearAllPoints()
  button:SetPoint("CENTER", _G.Minimap, "CENTER", x, y)
end

local function followCursor()
  local mx, my = _G.Minimap:GetCenter()
  local scale = _G.Minimap:GetEffectiveScale()
  local px, py = GetCursorPosition()
  settings.angle = Minimap.angleTo(mx, my, px / scale, py / scale)
  place()
end

local function create()
  button = CreateFrame("Button", "ProvisionerMinimapButton", _G.Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local background = button:CreateTexture(nil, "BACKGROUND")
  background:SetSize(20, 20)
  background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  background:SetPoint("TOPLEFT", 7, -5)

  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetSize(17, 17)
  icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_10")
  icon:SetPoint("TOPLEFT", 7, -6)
  button.icon = icon

  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetSize(53, 53)
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetPoint("TOPLEFT")

  button:SetScript("OnClick", function(_, mouseButton)
    GameTooltip:Hide()
    if mouseButton == "RightButton" then
      handlers.openPlanEditor()
    else
      handlers.toggleTracker()
    end
  end)
  button:SetScript("OnDragStart", function(self)
    if InCombatLockdown() then
      return
    end
    self:SetScript("OnUpdate", followCursor)
  end)
  button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
  end)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Provisioner")
    GameTooltip:AddLine("Left-click: tracker", 1, 1, 1)
    GameTooltip:AddLine("Right-click: Plan editor", 1, 1, 1)
    GameTooltip:AddLine("Drag: move around the minimap", 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", GameTooltip_Hide)
end

--- Shows or hides the button to match the settings. Callers check combat.
function Minimap.update()
  if not button then
    return
  end
  if settings.hide then
    button:Hide()
  else
    place()
    button:Show()
  end
end

--- Makes the button. db is ProvisionerDB; h holds toggleTracker and
--- openPlanEditor. Called once, from ADDON_LOADED.
function Minimap.setup(db, h)
  settings = Minimap.settings(db)
  handlers = h
  if not _G.Minimap or button then
    return
  end
  create()
  Minimap.update()
end

--- Shows or hides the button and saves the choice.
function Minimap.setHidden(hidden)
  if InCombatLockdown() then
    return false
  end
  settings.hide = hidden and true or false
  Minimap.update()
  return true
end

function Minimap.isHidden()
  return settings ~= nil and settings.hide
end

return Minimap
