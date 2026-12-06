-- Game layer: the recorder. While on (/prov record), it saves what the
-- Forever client shows at merchant, trainer and quest windows into
-- ProvisionerDB.recordings: the NPC, its zone and faction, where the player
-- stood, the client build, and what the NPC offers. tools/data/verify.py turns
-- these into confirmed Sources (tools/data/confirmed.json), so curated data
-- can be checked by playing instead of by hand research.
--
-- Only reads the game; never touches a frame, so it is safe in combat.

local _, ns = ...

local Recorder = {}
ns.Recorder = Recorder

local YELLOW = "|cffffd100"

local function db()
  ProvisionerDB = ProvisionerDB or {}
  ProvisionerDB.recordings = ProvisionerDB.recordings or {}
  return ProvisionerDB
end

function Recorder.isOn()
  return db().recording == true
end

local function say(text)
  print(YELLOW .. "Provisioner:|r " .. text)
end

local function round1(v)
  return math.floor(v * 1000 + 0.5) / 10
end

-- Where the player stands: zone text, UI map id and 0-100 coordinates.
-- Coordinates are nil where the client has none (instances).
local function where()
  local spot = { zone = GetRealZoneText() }
  if C_Map and C_Map.GetBestMapForUnit then
    local map = C_Map.GetBestMapForUnit("player")
    spot.map = map
    local pos = map and C_Map.GetPlayerMapPosition(map, "player")
    if pos then
      local x, y = pos:GetXY()
      if x and y and (x > 0 or y > 0) then
        spot.x, spot.y = round1(x), round1(y)
      end
    end
  end
  return spot
end

local function build()
  local version, buildNumber = GetBuildInfo()
  return version, buildNumber
end

-- One record per kind and NPC; a later visit updates it and adds to its lists.
local function record(kind, fill)
  local npcId = ns.Vendor.npcIdFromGuid(UnitGUID("npc"))
  if not npcId then
    return nil
  end
  local key = kind .. ":" .. npcId
  local rec = db().recordings[key] or { kind = kind, npcId = npcId }
  local spot = where()
  local version, buildNumber = build()
  rec.npc = UnitName("npc")
  rec.faction = UnitFactionGroup("npc")
  rec.zone, rec.map, rec.x, rec.y = spot.zone, spot.map, spot.x, spot.y
  rec.build, rec.buildNumber = version, buildNumber
  rec.time = time()
  fill(rec)
  db().recordings[key] = rec
  return rec
end

local function addOnce(list, value)
  for _, v in ipairs(list) do
    if v == value then
      return false
    end
  end
  list[#list + 1] = value
  return true
end

local function recordMerchant()
  local vendor = ns.Vendor.read()
  local rec = record("vendor", function(rec)
    rec.items = rec.items or {}
    for _, item in ipairs(vendor.items) do
      if item.item then
        addOnce(rec.items, item.item)
      end
    end
  end)
  if rec then
    say("recorded " .. rec.npc .. " (" .. #rec.items .. " items).")
  end
end

local function recordTrainer()
  local rec = record("trainer", function(rec)
    rec.services = {}
    if GetNumTrainerServices and GetTrainerServiceInfo then
      for i = 1, GetNumTrainerServices() or 0 do
        local name, sub = GetTrainerServiceInfo(i)
        if name then
          rec.services[#rec.services + 1] = sub and sub ~= "" and (name .. "|" .. sub) or name
        end
      end
    end
  end)
  if rec then
    say("recorded trainer " .. rec.npc .. " (" .. #rec.services .. " services shown).")
  end
end

local function recordQuests(questIds)
  local added = 0
  local rec = record("questgiver", function(rec)
    rec.quests = rec.quests or {}
    for _, id in ipairs(questIds) do
      if addOnce(rec.quests, id) then
        added = added + 1
      end
    end
  end)
  if rec and added > 0 then
    say("recorded " .. added .. " quest(s) from " .. rec.npc .. ".")
  end
end

local function gossipQuests()
  local ids = {}
  if C_GossipInfo and C_GossipInfo.GetAvailableQuests then
    for _, info in ipairs(C_GossipInfo.GetAvailableQuests() or {}) do
      if info.questID then
        ids[#ids + 1] = info.questID
      end
    end
  end
  return ids
end

local handlers = {
  MERCHANT_SHOW = recordMerchant,
  TRAINER_SHOW = function()
    -- The trainer list fills in after the event; read it on the next frame.
    C_Timer.After(0, recordTrainer)
  end,
  QUEST_DETAIL = function()
    local id = GetQuestID and GetQuestID()
    if id and id > 0 then
      recordQuests({ id })
    end
  end,
  GOSSIP_SHOW = function()
    local ids = gossipQuests()
    if #ids > 0 then
      recordQuests(ids)
    end
  end,
}

local frame = CreateFrame("Frame")
for event in pairs(handlers) do
  pcall(frame.RegisterEvent, frame, event)
end
frame:SetScript("OnEvent", function(_, event)
  if not Recorder.isOn() then
    return
  end
  local ok, err = pcall(handlers[event])
  if not ok then
    say("could not record (" .. event .. "): " .. tostring(err))
  end
end)

local function count()
  local n = 0
  for _ in pairs(db().recordings) do
    n = n + 1
  end
  return n
end

--- /prov record [on|off|clear]. With no argument, toggles.
function Recorder.command(arg)
  arg = (arg or ""):lower()
  if arg == "clear" then
    db().recordings = {}
    say("recordings cleared.")
    return
  end
  if arg == "on" then
    db().recording = true
  elseif arg == "off" then
    db().recording = false
  else
    db().recording = not Recorder.isOn()
  end
  say("recorder " .. (Recorder.isOn() and "on" or "off") .. " (" .. count() .. " NPCs recorded). "
    .. "Open vendors, trainers and quest givers; /reload or log out to save.")
end

return Recorder
