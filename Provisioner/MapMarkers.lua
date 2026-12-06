-- Game layer: world map markers at the located vendor and trainer Sources of
-- Needed Requirements, drawn from Core.mapMarkers only. Markers show on the
-- zone's own map. Turned on and off by the account-wide "Map markers"
-- setting. Never touched in combat (see Provisioner.lua).

local _, ns = ...

local MapMarkers = {}
ns.MapMarkers = MapMarkers

local PIN_SIZE = 16

local markers = {}
local enabled = true
local pins = {}
local hooked = false

local function pin(index, parent)
  local p = pins[index]
  if not p then
    p = CreateFrame("Frame", nil, parent)
    p:SetSize(PIN_SIZE, PIN_SIZE)
    p.icon = p:CreateTexture(nil, "OVERLAY")
    p.icon:SetAllPoints()
    p.icon:SetTexture("Interface\\Minimap\\Tracking\\Banker")
    p.icon:SetVertexColor(1, 0.82, 0)
    p:EnableMouse(true)
    p:SetScript("OnEnter", function(self)
      local m = self.marker
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText("Provisioner: " .. (m.npc or m.zone))
      for _, r in ipairs(m.requirements) do
        local what = r.quantity and (r.name .. ": " .. r.quantity) or ((r.action or "") .. " " .. (r.name or ""))
        GameTooltip:AddLine(what .. " for " .. r.goalName, 1, 1, 1, true)
      end
      GameTooltip:Show()
    end)
    p:SetScript("OnLeave", GameTooltip_Hide)
    pins[index] = p
  end
  return p
end

local function draw()
  if InCombatLockdown() or not WorldMapFrame then
    return
  end
  for _, p in ipairs(pins) do
    p:Hide()
  end
  if not enabled or not WorldMapFrame:IsShown() then
    return
  end
  local mapId = WorldMapFrame:GetMapID()
  local canvas = WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child
  if not mapId or not canvas then
    return
  end
  local width, height = canvas:GetWidth(), canvas:GetHeight()
  local index = 0
  for _, m in ipairs(markers) do
    if ns.Waypoint.mapIdFor(m.zone) == mapId then
      index = index + 1
      local p = pin(index, canvas)
      p.marker = m
      p:SetFrameLevel(canvas:GetFrameLevel() + 20)
      p:ClearAllPoints()
      p:SetPoint("CENTER", canvas, "TOPLEFT", width * m.x / 100, -height * m.y / 100)
      p:Show()
    end
  end
end

local function hook()
  if hooked or not WorldMapFrame then
    return
  end
  hooked = true
  WorldMapFrame:HookScript("OnShow", draw)
  if WorldMapFrame.OnMapChanged then
    hooksecurefunc(WorldMapFrame, "OnMapChanged", draw)
  end
end

--- Takes Core.mapMarkers's answer and whether the setting is on, and redraws
--- if the map is open. Callers check combat lockdown first.
function MapMarkers.update(list, on)
  markers, enabled = list, on
  hook()
  draw()
end
