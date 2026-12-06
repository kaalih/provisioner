-- Game layer: vendor highlights, side panel and Buy buttons. Reads the open
-- merchant into the vendor shape Core.vendorMatches takes (see CoreVendor.lua)
-- and draws the answer. Nothing is bought without a click, Blizzard functions
-- are only post-hooked (hooksecurefunc), and no UI change is made in combat.

local _, ns = ...

local Vendor = {}
ns.Vendor = Vendor

local PANEL_WIDTH = 240
local PADDING = 10
local ROW_HEIGHT = 36
local TOP_OFFSET = 30
local BUY_WIDTH = 64

local GREY = "|cffa0a0a0"

local panel
local rows = {}
local glows = {}
local currentMatches = {}

-- The NPC id from the vendor's GUID ("Creature-0-x-x-x-<npcId>-x"). A Forever
-- hotfix obfuscates parts of creature GUIDs, so this may fail; the core then
-- matches by name plus zone.
function Vendor.npcIdFromGuid(guid)
  if type(guid) ~= "string" then
    return nil
  end
  local unitType, _, _, _, _, id = strsplit("-", guid)
  if unitType ~= "Creature" and unitType ~= "Vehicle" then
    return nil
  end
  return tonumber(id)
end

-- One merchant slot: item id, items per purchase, purchases in stock (-1 is
-- unlimited) and the most items one buy call may ask for. Uses
-- C_MerchantFrame.GetItemInfo where the client has it, else the Classic
-- GetMerchantItemInfo.
local function merchantItem(index)
  local itemId = GetMerchantItemID and GetMerchantItemID(index)
  if not itemId then
    local link = GetMerchantItemLink(index)
    itemId = link and tonumber(link:match("item:(%d+)"))
  end
  if not itemId then
    return nil
  end
  local name, stack, available
  if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
    local ok, info = pcall(C_MerchantFrame.GetItemInfo, index)
    if ok and type(info) == "table" then
      name, stack, available = info.name, info.stackCount, info.numAvailable
    end
  end
  if name == nil and GetMerchantItemInfo then
    local _
    name, _, _, stack, available = GetMerchantItemInfo(index)
  end
  return {
    index = index,
    item = itemId,
    name = name,
    stack = stack or 1,
    available = available or -1,
    maxPerCall = GetMerchantItemMaxStack and GetMerchantItemMaxStack(index) or nil,
  }
end

--- The open merchant as the core's vendor shape.
function Vendor.read()
  local guid = UnitGUID("npc")
  local vendor = {
    zone = GetRealZoneText(),
    npcId = Vendor.npcIdFromGuid(guid),
    npcName = UnitName("npc"),
    items = {},
  }
  for index = 1, GetMerchantNumItems() do
    local item = merchantItem(index)
    if item then
      vendor.items[#vendor.items + 1] = item
    end
  end
  return vendor
end

local function glowFor(button)
  local glow = glows[button]
  if not glow then
    glow = button:CreateTexture(nil, "OVERLAY")
    glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    glow:SetBlendMode("ADD")
    glow:SetVertexColor(1, 0.82, 0)
    glow:SetPoint("CENTER")
    glow:SetSize(button:GetWidth() * 1.8, button:GetHeight() * 1.8)
    glows[button] = glow
  end
  return glow
end

-- Highlights the matches on the merchant page shown now. Only our own
-- textures on the item buttons are shown or hidden.
local function drawHighlights()
  local byIndex = {}
  for _, match in ipairs(currentMatches) do
    byIndex[match.index] = true
  end
  local perPage = MERCHANT_ITEMS_PER_PAGE or 10
  local page = MerchantFrame.page or 1
  local buyTab = MerchantFrame.selectedTab == nil or MerchantFrame.selectedTab == 1
  for i = 1, perPage do
    local button = _G["MerchantItem" .. i .. "ItemButton"]
    if button then
      local index = (page - 1) * perPage + i
      if buyTab and byIndex[index] and button:IsShown() then
        glowFor(button):Show()
      elseif glows[button] then
        glows[button]:Hide()
      end
    end
  end
end

local function hideHighlights()
  for _, glow in pairs(glows) do
    glow:Hide()
  end
end

local function buyLabel(match)
  return "Buy " .. match.buy
end

local function row(index)
  local line = rows[index]
  if not line then
    line = CreateFrame("Frame", nil, panel)
    line:SetSize(PANEL_WIDTH - 2 * PADDING, ROW_HEIGHT)
    line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    line.text:SetJustifyH("LEFT")
    line.text:SetPoint("TOPLEFT")
    line.text:SetWidth(PANEL_WIDTH - 2 * PADDING - BUY_WIDTH - 4)
    line.buy = CreateFrame("Button", nil, line, "UIPanelButtonTemplate")
    line.buy:SetSize(BUY_WIDTH, 20)
    line.buy:SetPoint("TOPRIGHT")
    line.buy:SetScript("OnClick", function(self)
      ns.vendorBuy(self.item)
    end)
    line.buy:SetScript("OnEnter", function(self)
      local match = self.match
      if not match then
        return
      end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(buyLabel(match) .. " " .. (match.itemName or "?"))
      for _, purpose in ipairs(match.purposes) do
        GameTooltip:AddLine(purpose, 1, 1, 1, true)
      end
      if match.short then
        GameTooltip:AddLine("The vendor has fewer than you need.", 1, 0.5, 0.5, true)
      end
      GameTooltip:Show()
    end)
    line.buy:SetScript("OnLeave", GameTooltip_Hide)
    rows[index] = line
  end
  return line
end

local function createPanel()
  panel = CreateFrame("Frame", "ProvisionerVendorPanel", MerchantFrame, "BasicFrameTemplateWithInset")
  panel:SetSize(PANEL_WIDTH, 80)
  panel:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", 4, 0)
  panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  panel.title:SetPoint("TOP", 0, -5)
  panel.title:SetText("Provisioner")
  panel:Hide()
end

--- Draws highlights and the side panel for Core.vendorMatches' answer.
--- Callers check combat lockdown first. With no matches, the panel hides.
function Vendor.render(matches)
  currentMatches = matches or {}
  if not panel then
    createPanel()
  end
  drawHighlights()
  for _, line in ipairs(rows) do
    line:Hide()
  end
  if #currentMatches == 0 then
    panel:Hide()
    return
  end
  local y = -TOP_OFFSET
  for i, match in ipairs(currentMatches) do
    local line = row(i)
    local text = (match.itemName or "?") .. ": need " .. match.need .. ", have " .. match.have
    text = text .. "\n" .. GREY .. "for " .. table.concat(match.goals, ", ") .. "|r"
    line.text:SetText(text)
    line.buy.item = match.item
    line.buy.match = match
    if match.buy > 0 then
      line.buy:SetText(buyLabel(match))
      line.buy:Enable()
    else
      line.buy:SetText("Sold out")
      line.buy:Disable()
    end
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", PADDING, y)
    line:Show()
    y = y - ROW_HEIGHT
  end
  panel:SetHeight(-y + PADDING)
  panel:Show()
end

--- Clears our highlights and hides the panel (merchant closed).
function Vendor.clear()
  currentMatches = {}
  hideHighlights()
  if panel then
    panel:Hide()
  end
end

--- Redraws the highlights for the page shown now (paging, buy/buyback tab).
function Vendor.redrawHighlights()
  if MerchantFrame and MerchantFrame:IsShown() then
    drawHighlights()
  end
end

--- Buys a match's buy calls. Only ever called from a Buy button click.
--- BuyMerchantItem's quantity counts items on current clients but counted
--- stacks before patch 4.1 (warcraft.wiki.gg, API BuyMerchantItem), and
--- Forever's rule is unchecked. For an item sold in stacks, each purchase is
--- bought with no quantity, which buys one stack under either rule.
function Vendor.buy(match)
  local stack = match.stack or 1
  for _, quantity in ipairs(match.calls) do
    if stack > 1 then
      for _ = 1, math.floor(quantity / stack) do
        BuyMerchantItem(match.index)
      end
    else
      BuyMerchantItem(match.index, quantity)
    end
  end
end
