-- Game layer: trainer and quest giver lines. At a trainer, a small panel
-- beside the trainer window lists Core.trainerLines ("You can learn Expert
-- Cooking here"). In a quest window for a quest pickup Requirement, one line
-- under the quest text says why it matters (Core.questLine). Never touched
-- in combat (see Provisioner.lua).

local _, ns = ...

local Trainer = {}
ns.Trainer = Trainer

local WIDTH = 280
local PADDING = 10
local LINE_HEIGHT = 28
local TOP_OFFSET = 30

local YELLOW, GREY = "|cffffd100", "|cffa0a0a0"

local panel, questLine
local texts = {}

--- The open trainer: { zone, npcId, npcName, services = { [name] = true } }.
--- The NPC is identified like vendors (GUID, else name plus zone). Services
--- come from GetTrainerServiceInfo where the client has it.
function Trainer.read()
  local trainer = {
    zone = GetRealZoneText(),
    npcId = ns.Vendor.npcIdFromGuid(UnitGUID("npc")),
    npcName = UnitName("npc"),
    services = {},
  }
  if GetNumTrainerServices and GetTrainerServiceInfo then
    for i = 1, GetNumTrainerServices() or 0 do
      local name = GetTrainerServiceInfo(i)
      if name then
        trainer.services[name] = true
      end
    end
  end
  return trainer
end

local function createPanel()
  panel = CreateFrame("Frame", "ProvisionerTrainerPanel", UIParent, "BasicFrameTemplateWithInset")
  panel:SetSize(WIDTH, 80)
  panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  panel.title:SetPoint("TOP", 0, -5)
  panel.title:SetText("Provisioner")
  panel:Hide()
end

local function anchorPanel()
  panel:ClearAllPoints()
  local trainerFrame = ClassTrainerFrame
  if trainerFrame and trainerFrame:IsShown() then
    panel:SetParent(trainerFrame)
    panel:SetPoint("TOPLEFT", trainerFrame, "TOPRIGHT", 4, 0)
  else
    panel:SetParent(UIParent)
    panel:SetPoint("LEFT", UIParent, "LEFT", 40, 80)
  end
end

--- Shows Core.trainerLines' answer; hides the panel when it is empty.
--- Callers check combat lockdown first.
function Trainer.render(lines)
  if not panel then
    createPanel()
  end
  for _, text in ipairs(texts) do
    text:Hide()
  end
  if #lines == 0 then
    panel:Hide()
    return
  end
  anchorPanel()
  local y = -TOP_OFFSET
  for i, line in ipairs(lines) do
    local text = texts[i]
    if not text then
      text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      text:SetJustifyH("LEFT")
      text:SetWidth(WIDTH - 2 * PADDING)
      texts[i] = text
    end
    text:SetText(YELLOW .. line.text .. "|r\n" .. GREY .. "for " .. line.goalName .. "|r")
    text:ClearAllPoints()
    text:SetPoint("TOPLEFT", PADDING, y)
    text:Show()
    y = y - LINE_HEIGHT
  end
  panel:SetHeight(-y + PADDING)
  panel:Show()
end

function Trainer.clear()
  if panel then
    panel:Hide()
  end
end

--- Shows Core.questLine's answer under the open quest window, or hides the
--- line when it is nil. Callers check combat lockdown first.
function Trainer.renderQuestLine(line)
  if not line then
    Trainer.clearQuestLine()
    return
  end
  if not questLine then
    questLine = CreateFrame("Frame", "ProvisionerQuestLine", UIParent, "BackdropTemplate")
    questLine:SetSize(300, 28)
    if questLine.SetBackdrop then
      questLine:SetBackdrop({
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
      })
      questLine:SetBackdropColor(0, 0, 0, 0.8)
    end
    questLine.text = questLine:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    questLine.text:SetPoint("CENTER")
    questLine:Hide()
  end
  questLine.text:SetText("Provisioner: " .. line.text .. GREY .. " (" .. table.concat(line.goals, ", ") .. ")|r")
  questLine:SetWidth(questLine.text:GetStringWidth() + 24)
  questLine:ClearAllPoints()
  if QuestFrame and QuestFrame:IsShown() then
    questLine:SetPoint("TOP", QuestFrame, "BOTTOM", 0, -2)
  else
    questLine:SetPoint("TOP", UIParent, "TOP", 0, -100)
  end
  questLine:Show()
end

function Trainer.clearQuestLine()
  if questLine then
    questLine:Hide()
  end
end
