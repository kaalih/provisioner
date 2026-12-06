-- Game layer: the zone banner. A compact clickable line near the top of the
-- screen, "Provisioner: N things to do in <zone>". Clicking it opens the
-- tracker on Here. It hides itself after a while. Never shown in combat
-- (see Provisioner.lua).

local _, ns = ...

local Banner = {}
ns.Banner = Banner

local SHOW_SECONDS = 12

local frame, hideTimer
-- Set when the hide timer ran out in combat; the banner hides after combat.
local expired = false

local function create()
  frame = CreateFrame("Button", "ProvisionerBannerFrame", UIParent, "BackdropTemplate")
  frame:SetSize(360, 30)
  frame:SetPoint("TOP", 0, -140)
  frame:SetFrameStrata("HIGH")
  if frame.SetBackdrop then
    frame:SetBackdrop({
      bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
      edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      edgeSize = 12,
      insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    frame:SetBackdropColor(0, 0, 0, 0.8)
  end
  frame.text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  frame.text:SetPoint("CENTER")
  frame:SetScript("OnClick", function()
    Banner.hide()
    ns.openHere()
  end)
  frame:Hide()
end

function Banner.hide()
  expired = false
  if hideTimer then
    hideTimer:Cancel()
    hideTimer = nil
  end
  if frame then
    frame:Hide()
  end
end

--- Shows the banner for Core.banner's answer. Callers check combat first.
function Banner.show(banner)
  if not frame then
    create()
  end
  local things = banner.count == 1 and "thing" or "things"
  frame.text:SetText("Provisioner: " .. banner.count .. " " .. things .. " to do in " .. banner.zone)
  frame:SetWidth(frame.text:GetStringWidth() + 30)
  frame:Show()
  if hideTimer then
    hideTimer:Cancel()
  end
  expired = false
  hideTimer = C_Timer.NewTimer(SHOW_SECONDS, function()
    hideTimer = nil
    if InCombatLockdown() then
      expired = true
    elseif frame then
      frame:Hide()
    end
  end)
end

--- Hides a banner whose time ran out during combat. Called after combat.
function Banner.hideIfExpired()
  if expired then
    Banner.hide()
  end
end
