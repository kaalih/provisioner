-- Game layer: sets a waypoint at a located Source. Uses TomTom when it is
-- installed (optional dependency), else the game's own map pin. The core
-- only knows zone names, so the map id is looked up by name here.

local _, ns = ...

local Waypoint = {}
ns.Waypoint = Waypoint

local AZEROTH_MAP_ID = 947
local mapIdsByName

-- Walks the map tree once and remembers every zone's map id by name.
local function mapIdFor(zone)
  if not mapIdsByName then
    mapIdsByName = {}
    if C_Map and C_Map.GetMapChildrenInfo then
      for _, info in ipairs(C_Map.GetMapChildrenInfo(AZEROTH_MAP_ID, nil, true) or {}) do
        if info.name and not mapIdsByName[info.name] then
          mapIdsByName[info.name] = info.mapID
        end
      end
    end
  end
  return mapIdsByName[zone]
end

Waypoint.mapIdFor = mapIdFor

--- Sets a waypoint at source ({ zone, x, y, npc }). Returns true when one
--- was set.
function Waypoint.set(source, title)
  local mapId = mapIdFor(source.zone)
  if not mapId then
    print("|cffffd100Provisioner:|r no map found for " .. tostring(source.zone) .. ".")
    return false
  end
  local x, y = source.x / 100, source.y / 100
  title = title or source.npc or source.zone
  if TomTom and TomTom.AddWaypoint then
    TomTom:AddWaypoint(mapId, x, y, { title = title, from = "Provisioner" })
    return true
  end
  if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapId) then
    print("|cffffd100Provisioner:|r can't pin " .. source.zone .. " on the map.")
    return false
  end
  C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapId, x, y))
  if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
  end
  print("|cffffd100Provisioner:|r map pin set at " .. title .. ", " .. source.zone .. ".")
  return true
end
