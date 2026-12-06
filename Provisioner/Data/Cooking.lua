-- Curated data: Cooking Goals.
--
-- Ids come from Forever-specific sources (Warcraft Tavern's WoW Forever cooking
-- guide). Daniel checked the Goal in game on 2026-12-06 (the cheese showed for
-- his cooks and was Done on his main, who had turned the quest in).

local _, ns = ...

local goals = {}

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
        { type = "vendor", zone = "Stormwind City", faction = "Alliance", npc = "Elaine Trias", npcId = 483 },
      },
    },
  },
}

ns.Data.addSet({
  name = "Cooking",
  clientVersion = "1.60.1",
  goals = goals,
})
