-- Curated data: Cooking Goals.
--
-- Ids come from Forever-specific sources (Warcraft Tavern's WoW Forever cooking
-- guide) and Classic databases, and are pending Daniel's in-game check. The
-- client version stamp and data check arrive with the data format ticket.

local _, ns = ...
ns = ns or {}
ns.Data = ns.Data or { goals = {} }

local goals = ns.Data.goals

goals[#goals + 1] = {
  id = "cooking-300",
  name = "Cooking 300",
  group = "Professions",
  suggestWhen = { profession = "Cooking" },
  requirements = {
    {
      id = "cooking-300-alterac-swiss",
      kind = "item",
      item = 8932, -- Alterac Swiss
      itemName = "Alterac Swiss",
      quantity = 20,
      purpose = "Clamlette Surprise, the Cooking 300 quest (Dirge Quikcleave, Gadgetzan, Tanaris)",
      doneWhen = { questTurnedIn = 6610 }, -- Clamlette Surprise
      -- Only for characters who have Cooking. No skill threshold, so the
      -- cheese shows early enough to buy it in Stormwind. Planned professions
      -- (#8) will lift this gate for characters who haven't learned it yet.
      gates = { profession = { name = "Cooking" } },
      sources = {
        { type = "vendor", zone = "Stormwind City", npc = "Elaine Trias", npcId = 483 },
      },
    },
  },
}

return ns.Data
