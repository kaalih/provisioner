-- Game layer: item tooltip lines. A secure post-hook appends the core's
-- tooltip lines (Core.tooltipLines) to item tooltips. The item index is kept
-- here and rebuilt lazily after Provisioner.lua invalidates it, so hovering
-- never scans the curated data. Nothing is added in combat.
--
-- Settings (account-wide, ProvisionerDB.tooltips):
--   enabled = true | false
--   where   = "bags" (bag and bank items only) | "all" (also vendor, loot,
--             Auction House and links)

local _, ns = ...

local Core = ns.Core
local ItemTooltip = {}
ns.ItemTooltip = ItemTooltip

local buildIndex -- function() returning a fresh index, set by setup
local index

-- Tooltip data getters for items in the player's bags or bank.
local BAG_GETTERS = { GetBagItem = true, GetBankItem = true }

function ItemTooltip.settings()
  ProvisionerDB = ProvisionerDB or {}
  local s = ProvisionerDB.tooltips
  if type(s) ~= "table" then
    s = {}
    ProvisionerDB.tooltips = s
  end
  if s.enabled == nil then
    s.enabled = true
  end
  if s.where ~= "bags" and s.where ~= "all" then
    s.where = "all"
  end
  return s
end

--- Drops the index; the next item tooltip rebuilds it.
function ItemTooltip.invalidate()
  index = nil
end

local function currentIndex()
  if not index and buildIndex then
    index = buildIndex()
  end
  return index
end

-- Whether the tooltip shows an item in the player's bags or bank. Uses the
-- tooltip data getter where the client has one, else the owner frame.
local function isBagItem(tooltip)
  if tooltip.GetPrimaryTooltipInfo then
    local info = tooltip:GetPrimaryTooltipInfo()
    if info and info.getterName then
      return BAG_GETTERS[info.getterName] == true
    end
  end
  local owner = tooltip.GetOwner and tooltip:GetOwner()
  local parent = owner and owner.GetParent and owner:GetParent()
  local name = parent and parent.GetName and parent:GetName() or ""
  return name:find("^ContainerFrame") ~= nil or name:find("Bank") ~= nil or name:find("Bag") ~= nil
end

local function itemIdOf(tooltip, data)
  if data and type(data.id) == "number" then
    return data.id
  end
  if tooltip.GetItem then
    local _, link = tooltip:GetItem()
    local id = link and link:match("item:(%d+)")
    return id and tonumber(id)
  end
  return nil
end

local function addLines(tooltip, data)
  if InCombatLockdown() then
    return
  end
  local settings = ItemTooltip.settings()
  if not settings.enabled then
    return
  end
  local itemId = itemIdOf(tooltip, data)
  if not itemId then
    return
  end
  local idx = currentIndex()
  if not idx or not idx[itemId] then
    return
  end
  local inBags = isBagItem(tooltip)
  if settings.where == "bags" and not inBags then
    return
  end
  local vendorOpen = MerchantFrame and MerchantFrame:IsShown()
  local lines = Core.tooltipLines(idx, itemId, { shift = IsShiftKeyDown(), keep = vendorOpen and inBags })
  for _, line in ipairs(lines) do
    local c = Core.TOOLTIP_COLORS[line.color]
    tooltip:AddLine(line.text, c[1], c[2], c[3], true)
  end
  if #lines > 0 then
    tooltip:Show()
  end
end

-- Redraws an open item tooltip when Shift is pressed or released.
local function onModifier(_, _, key)
  if key ~= "LSHIFT" and key ~= "RSHIFT" then
    return
  end
  if InCombatLockdown() or not GameTooltip:IsShown() then
    return
  end
  if GameTooltip.RefreshData then
    GameTooltip:RefreshData()
    return
  end
  -- No RefreshData (older tooltip code): run the owner's OnEnter again, which
  -- sets the item anew and so calls our hook. Only for bag and bank buttons,
  -- whose OnEnter just shows the item.
  local owner = GameTooltip:GetOwner()
  local onEnter = owner and owner.GetScript and owner:GetScript("OnEnter")
  if onEnter and isBagItem(GameTooltip) then
    onEnter(owner)
  end
end

--- Installs the hooks once. build() returns a fresh item index.
function ItemTooltip.setup(build)
  buildIndex = build
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, addLines)
  else
    GameTooltip:HookScript("OnTooltipSetItem", addLines)
    if ItemRefTooltip then
      ItemRefTooltip:HookScript("OnTooltipSetItem", addLines)
    end
  end
  local modifier = CreateFrame("Frame")
  modifier:RegisterEvent("MODIFIER_STATE_CHANGED")
  modifier:SetScript("OnEvent", onModifier)
end

--- /prov tooltips [on|off|bags|all]: shows or changes the tooltip settings.
function ItemTooltip.command(arg)
  local s = ItemTooltip.settings()
  arg = (arg or ""):lower()
  if arg == "on" then
    s.enabled = true
  elseif arg == "off" then
    s.enabled = false
  elseif arg == "bags" or arg == "all" then
    s.enabled = true
    s.where = arg
  elseif arg ~= "" then
    print("|cffffd100Provisioner:|r /prov tooltips on | off | bags | all")
    return
  end
  local where = s.where == "bags" and "bags and bank only" or "bags, vendor, loot, Auction House and links"
  print("|cffffd100Provisioner:|r item tooltips " .. (s.enabled and ("on (" .. where .. ")") or "off") .. ".")
end

return ItemTooltip
