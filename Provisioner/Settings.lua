-- Game layer: the Blizzard Settings panel entry (Options > AddOns >
-- Provisioner). It holds the account-wide display settings: item tooltips
-- and where they appear, map markers, the minimap button and the Here widget, plus buttons that
-- open the tracker and the Plan editor. Every change is saved at once and
-- followed by a refresh. Nothing changes in combat: a click then is undone.

local _, ns = ...

local Panel = {}
ns.SettingsPanel = Panel

local panel, category, h
local checks = {}

local function say(text)
  print("|cffffd100Provisioner:|r " .. text)
end

-- One checkbox with a label and a line of help under it. get() reads the
-- setting; set(value) saves it.
local function checkbox(key, label, help, get, set)
  local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  check:SetSize(26, 26)
  check.label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  check.label:SetPoint("LEFT", check, "RIGHT", 4, 1)
  check.label:SetText(label)
  check.help = check:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  check.help:SetPoint("TOPLEFT", check.label, "BOTTOMLEFT", 0, -2)
  check.help:SetWidth(520)
  check.help:SetJustifyH("LEFT")
  check.help:SetText(help)
  check.get = get
  check:SetScript("OnClick", function(self)
    if InCombatLockdown() then
      self:SetChecked(get())
      say("settings can be changed after combat.")
      return
    end
    set(self:GetChecked() and true or false)
    Panel.sync()
    h.refresh()
  end)
  checks[key] = check
  return check
end

local function button(text, onClick)
  local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  b:SetSize(150, 24)
  b:SetText(text)
  b:SetScript("OnClick", function()
    if InCombatLockdown() then
      say("that opens after combat.")
      return
    end
    -- The Settings panel sits above our windows; close it first.
    local frame = _G.SettingsPanel or _G.InterfaceOptionsFrame
    if frame and frame:IsShown() then
      HideUIPanel(frame)
    end
    onClick()
  end)
  return b
end

local function create()
  panel = CreateFrame("Frame", "ProvisionerSettingsPanel")
  panel.name = "Provisioner"

  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Provisioner")
  local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  sub:SetText("Display settings, shared by every character on this account.")

  local tracker = button("Open tracker", h.openTracker)
  tracker:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -14)
  local plan = button("Open Plan editor", h.openPlanEditor)
  plan:SetPoint("LEFT", tracker, "RIGHT", 10, 0)

  local tips = h.tooltipSettings
  local db = h.settings

  local tooltips = checkbox("tooltips", "Item tooltips",
    "Adds what an item is needed for to its tooltip.",
    function() return tips().enabled end,
    function(v) tips().enabled = v end)
  tooltips:SetPoint("TOPLEFT", tracker, "BOTTOMLEFT", -4, -18)

  local bagsOnly = checkbox("bagsOnly", "Only on items in my bags and bank",
    "Off: also on vendor, loot and Auction House items and on links.",
    function() return tips().where == "bags" end,
    function(v) tips().where = v and "bags" or "all" end)
  bagsOnly:SetPoint("TOPLEFT", tooltips, "BOTTOMLEFT", 20, -18)

  local markers = checkbox("markers", "Map markers",
    "Marks the places to buy, pick up or train on the world map.",
    function() return db().mapMarkers end,
    function(v) db().mapMarkers = v end)
  markers:SetPoint("TOPLEFT", bagsOnly, "BOTTOMLEFT", -20, -18)

  local minimap = checkbox("minimap", "Minimap button",
    "Left-click opens the tracker, right-click the Plan editor.",
    function() return not ns.Minimap.isHidden() end,
    function(v) ns.Minimap.setHidden(not v) end)
  minimap:SetPoint("TOPLEFT", markers, "BOTTOMLEFT", 0, -18)

  local widget = checkbox("widget", "Here widget",
    "An on-screen list of what to do in this zone, with a pin per row for a waypoint.",
    function() return db().hereWidget end,
    function(v) db().hereWidget = v end)
  widget:SetPoint("TOPLEFT", minimap, "BOTTOMLEFT", 0, -18)

  local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  hint:SetPoint("TOPLEFT", widget, "BOTTOMLEFT", 4, -22)
  hint:SetText("/prov opens the tracker, /prov plan the Plan editor, /prov widget the Here widget, /prov settings this page.")

  -- Slash commands can change settings while the panel is closed.
  panel:SetScript("OnShow", Panel.sync)
end

--- Makes the checkboxes match the saved settings.
function Panel.sync()
  for _, check in pairs(checks) do
    check:SetChecked(check.get() and true or false)
  end
  if checks.bagsOnly then
    local on = checks.tooltips:GetChecked()
    checks.bagsOnly:SetEnabled(on)
    checks.bagsOnly.label:SetFontObject(on and "GameFontHighlight" or "GameFontDisable")
  end
end

--- Registers the panel. handlers holds settings, tooltipSettings, refresh,
--- openTracker and openPlanEditor. Called once, from ADDON_LOADED.
function Panel.setup(handlers)
  if panel then
    return
  end
  h = handlers
  create()
  -- The Settings API is untested on Forever: if it is missing or errors,
  -- the old Interface Options list is used.
  local S = _G.Settings
  local registered = false
  if S and S.RegisterCanvasLayoutCategory and S.RegisterAddOnCategory then
    registered = pcall(function()
      category = S.RegisterCanvasLayoutCategory(panel, panel.name)
      S.RegisterAddOnCategory(category)
    end)
    if not registered then
      category = nil
    end
  end
  if not registered and InterfaceOptions_AddCategory then
    pcall(InterfaceOptions_AddCategory, panel)
  end
end

--- Opens the Settings window on this page.
function Panel.open()
  if InCombatLockdown() then
    say("settings open after combat.")
    return
  end
  local S = _G.Settings
  if category and S and S.OpenToCategory then
    local ok = pcall(function()
      S.OpenToCategory(category.GetID and category:GetID() or category.ID)
    end)
    if ok then
      return
    end
  end
  if InterfaceOptionsFrame_OpenToCategory then
    -- Called twice: the first call can land on the wrong page.
    InterfaceOptionsFrame_OpenToCategory(panel)
    InterfaceOptionsFrame_OpenToCategory(panel)
  else
    say("no settings window on this client; use /prov tooltips, /prov markers and /prov minimap.")
  end
end

return Panel
