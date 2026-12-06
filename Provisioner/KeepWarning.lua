-- Game layer: red borders on bag items that get the keep warning, while a
-- vendor is open. The set of items comes from Core.keepItems; this file only
-- finds bag buttons and draws borders. It never hooks or blocks selling: the
-- red tooltip line (ItemTooltip.lua) and the border only warn. Never touched
-- in combat (see Provisioner.lua).

local _, ns = ...

local KeepWarning = {}
ns.KeepWarning = KeepWarning

local MAX_CONTAINER_FRAMES = 13

local keep = {}
local active = false
local borders = {}
local hooked = {}

local function itemIdAt(bag, slot)
  if C_Container and C_Container.GetContainerItemID then
    return C_Container.GetContainerItemID(bag, slot)
  end
  return GetContainerItemID and GetContainerItemID(bag, slot)
end

local function borderFor(button)
  local border = borders[button]
  if not border then
    border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    border:SetBlendMode("ADD")
    border:SetVertexColor(1, 0.15, 0.15)
    border:SetPoint("CENTER")
    local w, h = button:GetSize()
    border:SetSize((w or 37) * 1.8, (h or 37) * 1.8)
    borders[button] = border
  end
  return border
end

-- Every item button of the open bag frames (combined bags or separate bags).
local function eachButton(fn)
  local frames = {}
  if ContainerFrameCombinedBags then
    frames[#frames + 1] = ContainerFrameCombinedBags
  end
  for i = 1, MAX_CONTAINER_FRAMES do
    local frame = _G["ContainerFrame" .. i]
    if frame then
      frames[#frames + 1] = frame
    end
  end
  for _, frame in ipairs(frames) do
    if frame:IsShown() then
      if frame.EnumerateValidItems then
        for _, button in frame:EnumerateValidItems() do
          fn(button)
        end
      else
        local name = frame:GetName()
        for i = 1, (frame.size or 36) do
          local button = _G[name .. "Item" .. i]
          if button then
            fn(button)
          end
        end
      end
    end
  end
end

local function bagAndSlot(button)
  local bag = button.GetBagID and button:GetBagID() or (button:GetParent() and button:GetParent():GetID())
  local slot = button:GetID()
  return bag, slot
end

local function draw()
  if InCombatLockdown() then
    return
  end
  for _, border in pairs(borders) do
    border:Hide()
  end
  if not active then
    return
  end
  eachButton(function(button)
    local bag, slot = bagAndSlot(button)
    local itemId = bag and slot and itemIdAt(bag, slot)
    if itemId and keep[itemId] then
      borderFor(button):Show()
    end
  end)
end

-- Bags opened, or switching between combined and separate bags, redraw.
local function hookFrames()
  local function hookFrame(frame)
    if frame and not hooked[frame] then
      hooked[frame] = true
      frame:HookScript("OnShow", function()
        C_Timer.After(0, draw)
      end)
    end
  end
  hookFrame(ContainerFrameCombinedBags)
  for i = 1, MAX_CONTAINER_FRAMES do
    hookFrame(_G["ContainerFrame" .. i])
  end
end

--- Draws borders for Core.keepItems' answer while a vendor is open. Callers
--- check combat lockdown first.
function KeepWarning.show(items)
  keep, active = items or {}, true
  hookFrames()
  draw()
end

--- Removes every border (vendor closed).
function KeepWarning.clear()
  keep, active = {}, false
  draw()
end
