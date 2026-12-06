-- Curated data: dungeon Goals, one per dungeon per faction, listing the
-- dungeon quests a character picks up outside the dungeon.
--
-- DRAFT, NOT CHECKED IN FOREVER. Quest ids, names, givers and prerequisites
-- come from the WoW Forever quest guides on warcrafttavern.com/forever
-- (Dec 2026). Giver coordinates marked "coords: Classic" come from the
-- Classic-era Questie database and must be checked in Forever; those marked
-- "coords: ForeverDB" were Classic ones that sat elsewhere on Forever's
-- redrawn maps (tools/data/coords.py checks them all); ids of quests
-- that exist in Classic were cross-checked against that database too.
-- Generated, then hand-checked; see PR for the Forever verification list.
--
-- Quests a neutral NPC gives to both factions appear in both factions'
-- Goals, with their own Requirement ids. Gates: minLevel is the quest's
-- required level; questsDone is its immediate prerequisite, so a chain step
-- only shows once the step before it is done. Quests started from an item,
-- from inside the dungeon, by one class or race only, and dungeon keys and
-- attunements (out of scope for v1) are left out.

local _, ns = ...

local goals = {}

goals[#goals + 1] = {
  id = "dungeons-ragefire-chasm-horde",
  name = "Ragefire Chasm",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-ragefire-chasm-horde-5723",
      kind = "quest",
      quest = 5723,
      questName = "Testing an Enemy's Strength",
      purpose = "Ragefire Chasm quest; pick it up before you go in",
      gates = { minLevel = 9 },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Rahauro", npcId = 11833, x = 70.1, y = 29.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-ragefire-chasm-horde-5722",
      kind = "quest",
      quest = 5722,
      questName = "Searching for the Lost Satchel",
      purpose = "Ragefire Chasm quest; pick it up before you go in",
      gates = { minLevel = 9 },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Rahauro", npcId = 11833, x = 70.1, y = 29.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-ragefire-chasm-horde-5761",
      kind = "quest",
      quest = 5761,
      questName = "Slaying the Beast",
      purpose = "Ragefire Chasm quest; pick it up before you go in",
      gates = { minLevel = 9 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Neeru Fireblade", npcId = 3216, x = 49.5, y = 50.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-ragefire-chasm-horde-5725",
      kind = "quest",
      quest = 5725,
      questName = "The Power to Destroy...",
      purpose = "Ragefire Chasm quest; pick it up before you go in",
      gates = { minLevel = 9 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Varimathras", npcId = 2425, x = 56.2, y = 92.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-ragefire-chasm-horde-5726",
      kind = "quest",
      quest = 5726,
      questName = "Hidden Enemies",
      purpose = "Ragefire Chasm quest; pick it up before you go in; starts the Hidden Enemies chain, whose third step is in Ragefire Chasm",
      gates = { minLevel = 9 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Thrall", npcId = 4949, x = 31.7, y = 37.8 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-wailing-caverns-alliance",
  name = "Wailing Caverns",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-wailing-caverns-alliance-1487",
      kind = "quest",
      quest = 1487,
      questName = "Deviate Eradication",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Ebru", npcId = 5768, x = 46.0, y = 35.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-alliance-1486",
      kind = "quest",
      quest = 1486,
      questName = "Deviate Hides",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 13 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Nalpak", npcId = 5767, x = 46.0, y = 35.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-alliance-959",
      kind = "quest",
      quest = 959,
      questName = "Trouble at the Docks",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 14 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Crane Operator Bigglefuzz", npcId = 3665, x = 63.1, y = 37.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-alliance-865",
      kind = "quest",
      quest = 865,
      questName = "Raptor Horns",
      purpose = "Wailing Caverns quest; pick it up before you go in; unlocks Smart Drinks",
      gates = { minLevel = 13 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-alliance-1491",
      kind = "quest",
      quest = 1491,
      questName = "Smart Drinks",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 13, questsDone = { 865 } },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-wailing-caverns-horde",
  name = "Wailing Caverns",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-wailing-caverns-horde-962",
      kind = "quest",
      quest = 962,
      questName = "Serpentbloom",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 14 },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Apothecary Zamah", npcId = 3419, x = 22.8, y = 20.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-886",
      kind = "quest",
      quest = 886,
      questName = "The Barrens Oases",
      purpose = "Wailing Caverns quest; pick it up before you go in; starts the Barrens oases chain that leads to Leaders of the Fang",
      gates = { minLevel = 10 },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Arch Druid Hamuul Runetotem", npcId = 5769, x = 78.6, y = 28.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-914",
      kind = "quest",
      quest = 914,
      questName = "Leaders of the Fang",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 11, questsDone = { 1490 } },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Nara Wildmane", npcId = 5770, x = 75.7, y = 31.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-1487",
      kind = "quest",
      quest = 1487,
      questName = "Deviate Eradication",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Ebru", npcId = 5768, x = 46.0, y = 35.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-1486",
      kind = "quest",
      quest = 1486,
      questName = "Deviate Hides",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 13 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Nalpak", npcId = 5767, x = 46.0, y = 35.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-959",
      kind = "quest",
      quest = 959,
      questName = "Trouble at the Docks",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 14 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Crane Operator Bigglefuzz", npcId = 3665, x = 63.1, y = 37.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-865",
      kind = "quest",
      quest = 865,
      questName = "Raptor Horns",
      purpose = "Wailing Caverns quest; pick it up before you go in; unlocks Smart Drinks",
      gates = { minLevel = 13 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-wailing-caverns-horde-1491",
      kind = "quest",
      quest = 1491,
      questName = "Smart Drinks",
      purpose = "Wailing Caverns quest; pick it up before you go in",
      gates = { minLevel = 13, questsDone = { 865 } },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-deadmines-alliance",
  name = "The Deadmines",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-deadmines-alliance-65",
      kind = "quest",
      quest = 65,
      questName = "The Defias Brotherhood",
      purpose = "The Deadmines quest; pick it up before you go in; starts the Defias Brotherhood chain that ends in The Deadmines",
      gates = { minLevel = 14 },
      sources = {
        { type = "questgiver", zone = "Westfall", faction = "Alliance", npc = "Gryan Stoutmantle", npcId = 234, x = 56.3, y = 47.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-deadmines-alliance-166",
      kind = "quest",
      quest = 166,
      questName = "The Defias Brotherhood",
      purpose = "The Deadmines quest; pick it up before you go in",
      gates = { minLevel = 14, questsDone = { 155 } },
      sources = {
        { type = "questgiver", zone = "Westfall", faction = "Alliance", npc = "Gryan Stoutmantle", npcId = 234, x = 56.3, y = 47.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-deadmines-alliance-214",
      kind = "quest",
      quest = 214,
      questName = "Red Silk Bandanas",
      purpose = "The Deadmines quest; pick it up before you go in",
      gates = { minLevel = 14, questsDone = { 155 } },
      sources = {
        { type = "questgiver", zone = "Westfall", faction = "Alliance", npc = "Scout Riell", npcId = 820, x = 56.7, y = 47.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-deadmines-alliance-168",
      kind = "quest",
      quest = 168,
      questName = "Collecting Memories",
      purpose = "The Deadmines quest; pick it up before you go in",
      gates = { minLevel = 14 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Wilder Thistlenettle", npcId = 656, x = 70.3, y = 40.8 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-deadmines-alliance-167",
      kind = "quest",
      quest = 167,
      questName = "Oh Brother...",
      purpose = "The Deadmines quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Wilder Thistlenettle", npcId = 656, x = 70.3, y = 40.8 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-deadmines-alliance-2040",
      kind = "quest",
      quest = 2040,
      questName = "Underground Assault",
      purpose = "The Deadmines quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Shoni the Shilent", npcId = 6579, x = 62.6, y = 34.1 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-deadmines-alliance-92742",
      kind = "quest",
      quest = 92742,
      questName = "Testing the Wells",
      purpose = "The Deadmines quest; pick it up before you go in; starts the Destruction in Deadmines chain",
      sources = {
        { type = "questgiver", zone = "Westfall", faction = "Alliance", npc = "Alba Fairmoon", npcId = 253092 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-shadowfang-keep-horde",
  name = "Shadowfang Keep",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-shadowfang-keep-horde-1098",
      kind = "quest",
      quest = 1098,
      questName = "Deathstalkers in Shadowfang",
      purpose = "Shadowfang Keep quest; pick it up before you go in",
      gates = { minLevel = 18 },
      sources = {
        { type = "questgiver", zone = "Silverpine Forest", faction = "Horde", npc = "High Executor Hadrec", npcId = 1952, x = 43.4, y = 40.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-shadowfang-keep-horde-1013",
      kind = "quest",
      quest = 1013,
      questName = "The Book of Ur",
      purpose = "Shadowfang Keep quest; pick it up before you go in",
      gates = { minLevel = 16 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Keeper Bel'dugur", npcId = 2934, x = 53.7, y = 54.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-shadowfang-keep-horde-1014",
      kind = "quest",
      quest = 1014,
      questName = "Arugal Must Die",
      purpose = "Shadowfang Keep quest; pick it up before you go in",
      gates = { minLevel = 18 },
      sources = {
        { type = "questgiver", zone = "Silverpine Forest", faction = "Horde", npc = "Dalar Dawnweaver", npcId = 1938, x = 44.2, y = 39.8 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-stockade-alliance",
  name = "The Stockade",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-stockade-alliance-386",
      kind = "quest",
      quest = 386,
      questName = "What Comes Around...",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 22 },
      sources = {
        { type = "questgiver", zone = "Redridge Mountains", faction = "Alliance", npc = "Guard Berton", npcId = 859, x = 21.2, y = 46.6 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stockade-alliance-377",
      kind = "quest",
      quest = 377,
      questName = "Crime and Punishment",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 22 },
      sources = {
        { type = "questgiver", zone = "Duskwood", faction = "Alliance", npc = "Councilman Millstipe", npcId = 270, x = 71.9, y = 47.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-stockade-alliance-387",
      kind = "quest",
      quest = 387,
      questName = "Quell The Uprising",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 22 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Warden Thelwater", npcId = 1719, x = 51.5, y = 69.4 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stockade-alliance-388",
      kind = "quest",
      quest = 388,
      questName = "The Color of Blood",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 22 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Nikova Raskol", npcId = 1721, x = 76.4, y = 63.7 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stockade-alliance-378",
      kind = "quest",
      quest = 378,
      questName = "The Fury Runs Deep",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 22, questsDone = { 303 } },
      sources = {
        { type = "questgiver", zone = "Wetlands", faction = "Alliance", npc = "Motley Garmason", npcId = 1074, x = 49.7, y = 18.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-stockade-alliance-389",
      kind = "quest",
      quest = 389,
      questName = "Bazil Thredd",
      purpose = "The Stockade quest; pick it up before you go in; after The Unsent Letter from Edwin VanCleef; leads to The Stockade Riots",
      gates = { minLevel = 16, questsDone = { 373 } },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Baros Alexston", npcId = 1646, x = 57.7, y = 47.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stockade-alliance-391",
      kind = "quest",
      quest = 391,
      questName = "The Stockade Riots",
      purpose = "The Stockade quest; pick it up before you go in",
      gates = { minLevel = 16, questsDone = { 389 } },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Warden Thelwater", npcId = 1719, x = 51.5, y = 69.4 }, -- coords: ForeverDB
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackfathom-deeps-alliance",
  name = "Blackfathom Deeps",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-blackfathom-deeps-alliance-78924",
      kind = "quest",
      quest = 78924,
      questName = "In Search of Thaelrid",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "Darnassus", faction = "Neutral", npc = "Dawnwatcher Shaedlass", npcId = 4786, x = 55.4, y = 25.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackfathom-deeps-alliance-78925",
      kind = "quest",
      quest = 78925,
      questName = "Twilight Falls",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "Darnassus", faction = "Neutral", npc = "Argent Guard Manados", npcId = 4784, x = 55.2, y = 24.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackfathom-deeps-alliance-78923",
      kind = "quest",
      quest = 78923,
      questName = "Knowledge in the Deeps",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 18 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Gerrig Bonegrip", npcId = 2786, x = 50.8, y = 5.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackfathom-deeps-alliance-78926",
      kind = "quest",
      quest = 78926,
      questName = "Researching the Corruption",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 18 },
      sources = {
        { type = "questgiver", zone = "Darkshore", faction = "Alliance", npc = "Gershala Nightwhisper", npcId = 8997, x = 38.3, y = 43.0 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackfathom-deeps-horde",
  name = "Blackfathom Deeps",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-blackfathom-deeps-horde-6563",
      kind = "quest",
      quest = 6563,
      questName = "The Essence of Aku'Mai",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 17 },
      sources = {
        { type = "questgiver", zone = "Ashenvale", faction = "Horde", npc = "Je'neu Sancrea", npcId = 12736, x = 11.6, y = 34.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackfathom-deeps-horde-908",
      kind = "quest",
      quest = 908,
      questName = "Amongst the Ruins",
      purpose = "Blackfathom Deeps quest; pick it up before you go in",
      gates = { minLevel = 21 },
      sources = {
        { type = "questgiver", zone = "Ashenvale", faction = "Horde", npc = "Je'neu Sancrea", npcId = 12736, x = 11.6, y = 34.3 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-gnomeregan-alliance",
  name = "Gnomeregan",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-gnomeregan-alliance-80137",
      kind = "quest",
      quest = 80137,
      questName = "Save Techbot's Brain!",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Tinkmaster Overspark", npcId = 7944, x = 69.5, y = 50.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80139",
      kind = "quest",
      quest = 80139,
      questName = "Gnogaine",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 20, questsDone = { 2927 } },
      sources = {
        { type = "questgiver", zone = "Dun Morogh", faction = "Alliance", npc = "Ozzie Togglevolt", npcId = 1268, x = 45.9, y = 49.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80182",
      kind = "quest",
      quest = 80182,
      questName = "The Only Cure is More Green Glow",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 20, questsDone = { 80139 } },
      sources = {
        { type = "questgiver", zone = "Dun Morogh", faction = "Alliance", npc = "Ozzie Togglevolt", npcId = 1268, x = 45.9, y = 49.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80143",
      kind = "quest",
      quest = 80143,
      questName = "Data Rescue",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 25 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Master Mechanic Castpipe", npcId = 7950, x = 69.8, y = 48.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80136",
      kind = "quest",
      quest = 80136,
      questName = "Essential Artificials",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 24 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Klockmort Spannerspan", npcId = 6169, x = 67.9, y = 46.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80181",
      kind = "quest",
      quest = 80181,
      questName = "Gyrodrillmatic Excavationators",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Shoni the Shilent", npcId = 6579, x = 62.6, y = 34.1 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-gnomeregan-alliance-80180",
      kind = "quest",
      quest = 80180,
      questName = "The Grand Betrayal",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 25 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "High Tinker Mekkatorque", npcId = 7937, x = 68.8, y = 49.0 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-gnomeregan-horde",
  name = "Gnomeregan",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-gnomeregan-horde-80132",
      kind = "quest",
      quest = 80132,
      questName = "Rig Wars",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 25 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Nogg", npcId = 3412, x = 76.0, y = 25.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-horde-80133",
      kind = "quest",
      quest = 80133,
      questName = "Chief Engineer Scooty",
      purpose = "Gnomeregan quest; pick it up before you go in; while Rig Wars is in your quest log",
      gates = { minLevel = 25 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Sovik", npcId = 3413, x = 75.5, y = 25.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-gnomeregan-horde-80134",
      kind = "quest",
      quest = 80134,
      questName = "Gnomer-gooooone!",
      purpose = "Gnomeregan quest; pick it up before you go in",
      gates = { minLevel = 25, questsDone = { 80133 } },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Neutral", npc = "Scooty", npcId = 7853, x = 27.6, y = 77.5 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-razorfen-kraul-alliance",
  name = "Razorfen Kraul",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-razorfen-kraul-alliance-1101",
      kind = "quest",
      quest = 1101,
      questName = "The Crone of the Kraul",
      purpose = "Razorfen Kraul quest; pick it up before you go in; after Lonebrow's Journal",
      gates = { minLevel = 29, questsDone = { 1100 } },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Alliance", npc = "Falfindel Waywarder", npcId = 4048, x = 89.6, y = 46.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-razorfen-kraul-alliance-1221",
      kind = "quest",
      quest = 1221,
      questName = "Blueleaf Tubers",
      purpose = "Razorfen Kraul quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-razorfen-kraul-horde",
  name = "Razorfen Kraul",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-razorfen-kraul-horde-1109",
      kind = "quest",
      quest = 1109,
      questName = "Going, Going, Guano!",
      purpose = "Razorfen Kraul quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Master Apothecary Faranell", npcId = 2055, x = 48.8, y = 69.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-razorfen-kraul-horde-1102",
      kind = "quest",
      quest = 1102,
      questName = "A Vengeful Fate",
      purpose = "Razorfen Kraul quest; pick it up before you go in",
      gates = { minLevel = 29 },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Auld Stonespire", npcId = 4451, x = 36.0, y = 59.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-razorfen-kraul-horde-1221",
      kind = "quest",
      quest = 1221,
      questName = "Blueleaf Tubers",
      purpose = "Razorfen Kraul quest; pick it up before you go in",
      gates = { minLevel = 20 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Mebok Mizzyrix", npcId = 3446, x = 62.4, y = 37.6 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-scarlet-monastery-alliance",
  name = "Scarlet Monastery",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-scarlet-monastery-alliance-6141",
      kind = "quest",
      quest = 6141,
      questName = "Brother Anton",
      purpose = "Scarlet Monastery quest; pick it up before you go in; starts the chain that ends with In the Name of the Light",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Brother Crowley", npcId = 12336, x = 52.6, y = 43.2 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-scarlet-monastery-alliance-1053",
      kind = "quest",
      quest = 1053,
      questName = "In the Name of the Light",
      purpose = "Scarlet Monastery quest; pick it up before you go in",
      gates = { minLevel = 34, questsDone = { 1052 } },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Alliance", npc = "Raleigh the Devout", npcId = 3980, x = 51.5, y = 58.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scarlet-monastery-alliance-1050",
      kind = "quest",
      quest = 1050,
      questName = "Mythology of the Titans",
      purpose = "Scarlet Monastery quest; pick it up before you go in",
      gates = { minLevel = 28 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Librarian Mae Paledust", npcId = 3979, x = 75.0, y = 12.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scarlet-monastery-alliance-96800",
      kind = "quest",
      quest = 96800,
      questName = "Past Due",
      purpose = "Scarlet Monastery quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Alterac Mountains", faction = "Alliance", npc = "Magus Olvek", npcId = 264265 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-scarlet-monastery-horde",
  name = "Scarlet Monastery",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-scarlet-monastery-horde-1048",
      kind = "quest",
      quest = 1048,
      questName = "Into The Scarlet Monastery",
      purpose = "Scarlet Monastery quest; pick it up before you go in",
      gates = { minLevel = 33 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Varimathras", npcId = 2425, x = 56.2, y = 92.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scarlet-monastery-horde-1113",
      kind = "quest",
      quest = 1113,
      questName = "Hearts of Zeal",
      purpose = "Scarlet Monastery quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 1109 } },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Master Apothecary Faranell", npcId = 2055, x = 48.8, y = 69.3 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-razorfen-downs-alliance",
  name = "Razorfen Downs",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-razorfen-downs-alliance-3636",
      kind = "quest",
      quest = 3636,
      questName = "Bring the Light",
      purpose = "Razorfen Downs quest; pick it up before you go in",
      gates = { minLevel = 39 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Archbishop Benedictus", npcId = 1284, x = 50.3, y = 45.5 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-razorfen-downs-alliance-6626",
      kind = "quest",
      quest = 6626,
      questName = "A Host of Evil",
      purpose = "Razorfen Downs quest; pick it up before you go in",
      gates = { minLevel = 28 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Myriam Moonsinger", npcId = 12866, x = 49.0, y = 94.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-razorfen-downs-horde",
  name = "Razorfen Downs",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-razorfen-downs-horde-3341",
      kind = "quest",
      quest = 3341,
      questName = "Bring the End",
      purpose = "Razorfen Downs quest; pick it up before you go in",
      gates = { minLevel = 37 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Andrew Brownell", npcId = 2308, x = 74.0, y = 33.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-razorfen-downs-horde-6626",
      kind = "quest",
      quest = 6626,
      questName = "A Host of Evil",
      purpose = "Razorfen Downs quest; pick it up before you go in",
      gates = { minLevel = 28 },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Myriam Moonsinger", npcId = 12866, x = 49.0, y = 94.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-uldaman-alliance",
  name = "Uldaman",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-uldaman-alliance-2500",
      kind = "quest",
      quest = 2500,
      questName = "Badlands Reagent Run",
      purpose = "Uldaman quest; pick it up before you go in; unlocks Uldaman Reagent Run",
      gates = { minLevel = 36 },
      sources = {
        { type = "questgiver", zone = "Loch Modan", faction = "Alliance", npc = "Ghak Healtouch", npcId = 1470, x = 37.1, y = 49.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-17",
      kind = "quest",
      quest = 17,
      questName = "Uldaman Reagent Run",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 36, questsDone = { 2500 } },
      sources = {
        { type = "questgiver", zone = "Loch Modan", faction = "Alliance", npc = "Ghak Healtouch", npcId = 1470, x = 37.1, y = 49.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-1360",
      kind = "quest",
      quest = 1360,
      questName = "Reclaimed Treasures",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 33 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Krom Stoutarm", npcId = 6294, x = 74.2, y = 9.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-2398",
      kind = "quest",
      quest = 2398,
      questName = "The Lost Dwarves",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 35 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Prospector Stormpike", npcId = 1356, x = 74.6, y = 11.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-707",
      kind = "quest",
      quest = 707,
      questName = "Ironband Wants You!",
      purpose = "Uldaman quest; pick it up before you go in; leads to Agmond's Fate",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Prospector Stormpike", npcId = 1356, x = 74.6, y = 11.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-704",
      kind = "quest",
      quest = 704,
      questName = "Agmond's Fate",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 707 } },
      sources = {
        { type = "questgiver", zone = "Loch Modan", faction = "Alliance", npc = "Prospector Ironband", npcId = 1344, x = 65.9, y = 65.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-alliance-709",
      kind = "quest",
      quest = 709,
      questName = "Solution to Doom",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Neutral", npc = "Theldurin the Lost", npcId = 2785, x = 51.4, y = 76.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-uldaman-horde",
  name = "Uldaman",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-uldaman-horde-2258",
      kind = "quest",
      quest = 2258,
      questName = "Badlands Reagent Run",
      purpose = "Uldaman quest; pick it up before you go in; unlocks Uldaman Reagent Run",
      gates = { minLevel = 36 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Jarkal Mossmeld", npcId = 6868, x = 2.4, y = 46.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-horde-2202",
      kind = "quest",
      quest = 2202,
      questName = "Uldaman Reagent Run",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 36, questsDone = { 2258 } },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Jarkal Mossmeld", npcId = 6868, x = 2.4, y = 46.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-horde-2342",
      kind = "quest",
      quest = 2342,
      questName = "Reclaimed Treasures",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 33 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Patrick Garrett", npcId = 5651, x = 62.3, y = 48.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-horde-2283",
      kind = "quest",
      quest = 2283,
      questName = "Necklace Recovery",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 37 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Dran Droffers", npcId = 6986, x = 59.5, y = 36.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-uldaman-horde-709",
      kind = "quest",
      quest = 709,
      questName = "Solution to Doom",
      purpose = "Uldaman quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Neutral", npc = "Theldurin the Lost", npcId = 2785, x = 51.4, y = 76.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-zulfarrak-alliance",
  name = "Zul'Farrak",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-zulfarrak-alliance-2988",
      kind = "quest",
      quest = 2988,
      questName = "Witherbark Cages",
      purpose = "Zul'Farrak quest; pick it up before you go in; starts the chain that ends with Nekrum's Medallion",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "The Hinterlands", faction = "Alliance", npc = "Gryphon Master Talonaxe", npcId = 5636, x = 9.8, y = 44.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2991",
      kind = "quest",
      quest = 2991,
      questName = "Nekrum's Medallion",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 2990 } },
      sources = {
        { type = "questgiver", zone = "Blasted Lands", faction = "Alliance", npc = "Thadius Grimshade", npcId = 8022, x = 66.9, y = 19.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2769",
      kind = "quest",
      quest = 2769,
      questName = "The Brassbolts Brothers",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Klockmort Spannerspan", npcId = 6169, x = 67.9, y = 46.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2770",
      kind = "quest",
      quest = 2770,
      questName = "Gahz'rilla",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 2769 } },
      sources = {
        { type = "questgiver", zone = "Thousand Needles", faction = "Neutral", npc = "Wizzle Brassbolts", npcId = 4453, x = 78.1, y = 77.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-3520",
      kind = "quest",
      quest = 3520,
      questName = "Screecher Spirits",
      purpose = "Zul'Farrak quest; pick it up before you go in; unlocks The Prophecy of Mosh'aru",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-3527",
      kind = "quest",
      quest = 3527,
      questName = "The Prophecy of Mosh'aru",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 3520 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2865",
      kind = "quest",
      quest = 2865,
      questName = "Scarab Shells",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Tran'rek", npcId = 7876, x = 51.6, y = 26.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-3042",
      kind = "quest",
      quest = 3042,
      questName = "Troll Temper",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Trenton Lighthammer", npcId = 7804, x = 51.4, y = 28.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2846",
      kind = "quest",
      quest = 2846,
      questName = "Tiara of the Deep",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Neutral", npc = "Tabetha", npcId = 6546, x = 46.1, y = 57.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-alliance-2768",
      kind = "quest",
      quest = 2768,
      questName = "Divino-matic Rod",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Chief Engineer Bilgewhizzle", npcId = 7407, x = 52.5, y = 28.5 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-zulfarrak-horde",
  name = "Zul'Farrak",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-zulfarrak-horde-2936",
      kind = "quest",
      quest = 2936,
      questName = "The Spider God",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 2935 } },
      sources = {
        { type = "questgiver", zone = "Durotar", faction = "Horde", npc = "Master Gadrin", npcId = 3188, x = 56.0, y = 74.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-2770",
      kind = "quest",
      quest = 2770,
      questName = "Gahz'rilla",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Thousand Needles", faction = "Neutral", npc = "Wizzle Brassbolts", npcId = 4453, x = 78.1, y = 77.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-3520",
      kind = "quest",
      quest = 3520,
      questName = "Screecher Spirits",
      purpose = "Zul'Farrak quest; pick it up before you go in; unlocks The Prophecy of Mosh'aru",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-3527",
      kind = "quest",
      quest = 3527,
      questName = "The Prophecy of Mosh'aru",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 3520 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-2865",
      kind = "quest",
      quest = 2865,
      questName = "Scarab Shells",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Tran'rek", npcId = 7876, x = 51.6, y = 26.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-3042",
      kind = "quest",
      quest = 3042,
      questName = "Troll Temper",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Trenton Lighthammer", npcId = 7804, x = 51.4, y = 28.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-2846",
      kind = "quest",
      quest = 2846,
      questName = "Tiara of the Deep",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Neutral", npc = "Tabetha", npcId = 6546, x = 46.1, y = 57.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-zulfarrak-horde-2768",
      kind = "quest",
      quest = 2768,
      questName = "Divino-matic Rod",
      purpose = "Zul'Farrak quest; pick it up before you go in",
      gates = { minLevel = 40 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Chief Engineer Bilgewhizzle", npcId = 7407, x = 52.5, y = 28.5 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-maraudon-alliance",
  name = "Maraudon",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-maraudon-alliance-7070",
      kind = "quest",
      quest = 7070,
      questName = "Shadowshard Fragments",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Alliance", npc = "Archmage Tervosh", npcId = 4967, x = 66.4, y = 49.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-alliance-7065",
      kind = "quest",
      quest = 7065,
      questName = "Corruption of Earth and Seed",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 45 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Keeper Marandis", npcId = 13698, x = 63.8, y = 10.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-alliance-7041",
      kind = "quest",
      quest = 7041,
      questName = "Vyletongue Corruption",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Alliance", npc = "Talendria", npcId = 11715, x = 68.5, y = 8.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-alliance-7028",
      kind = "quest",
      quest = 7028,
      questName = "Twisted Evils",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Willow", npcId = 13656, x = 62.2, y = 39.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-alliance-7044",
      kind = "quest",
      quest = 7044,
      questName = "Legends of Maraudon",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Cavindra", npcId = 13697, x = 32.1, y = 64.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-alliance-7067",
      kind = "quest",
      quest = 7067,
      questName = "The Pariah's Instructions",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 39 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Centaur Pariah", npcId = 13717, x = 50.4, y = 86.7 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-maraudon-horde",
  name = "Maraudon",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-maraudon-horde-96776",
      kind = "quest",
      quest = 96776,
      questName = "An'she's Radiance",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 43 },
      sources = {
        { type = "questgiver", zone = "Mulgore", faction = "Horde", npc = "Olana Brighthoof", npcId = 268557 },
      },
    },
    {
      id = "dungeons-maraudon-horde-7068",
      kind = "quest",
      quest = 7068,
      questName = "Shadowshard Fragments",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Uthel'nay", npcId = 7311, x = 39.2, y = 86.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-horde-7029",
      kind = "quest",
      quest = 7029,
      questName = "Vyletongue Corruption",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Horde", npc = "Vark Battlescar", npcId = 11823, x = 23.2, y = 70.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-horde-7064",
      kind = "quest",
      quest = 7064,
      questName = "Corruption of Earth and Seed",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 45 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Selendra", npcId = 13699, x = 26.9, y = 77.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-horde-7028",
      kind = "quest",
      quest = 7028,
      questName = "Twisted Evils",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Willow", npcId = 13656, x = 62.2, y = 39.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-horde-7044",
      kind = "quest",
      quest = 7044,
      questName = "Legends of Maraudon",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 41 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Cavindra", npcId = 13697, x = 32.1, y = 64.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-maraudon-horde-7067",
      kind = "quest",
      quest = 7067,
      questName = "The Pariah's Instructions",
      purpose = "Maraudon quest; pick it up before you go in",
      gates = { minLevel = 39 },
      sources = {
        { type = "questgiver", zone = "Desolace", faction = "Neutral", npc = "Centaur Pariah", npcId = 13717, x = 50.4, y = 86.7 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-sunken-temple-alliance",
  name = "Sunken Temple",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-sunken-temple-alliance-1448",
      kind = "quest",
      quest = 1448,
      questName = "In Search of The Temple",
      purpose = "Sunken Temple quest; pick it up before you go in; starts the chain that ends with Into The Temple of Atal'Hakkar",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Brohann Caskbelly", npcId = 5384, x = 69.4, y = 40.4 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-1475",
      kind = "quest",
      quest = 1475,
      questName = "Into The Temple of Atal'Hakkar",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 41, questsDone = { 1469 } },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Brohann Caskbelly", npcId = 5384, x = 69.4, y = 40.4 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-4143",
      kind = "quest",
      quest = 4143,
      questName = "Haze of Evil",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 47, questsDone = { 4142 } },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Neutral", npc = "Gregan Brewspewer", npcId = 7775, x = 45.1, y = 25.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-3445",
      kind = "quest",
      quest = 3445,
      questName = "The Sunken Temple",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Alliance", npc = "Angelas Moonbreeze", npcId = 7900, x = 31.8, y = 45.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-3444",
      kind = "quest",
      quest = 3444,
      questName = "The Stone Circle",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3445 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-3446",
      kind = "quest",
      quest = 3446,
      questName = "Into the Depths",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3444 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-3447",
      kind = "quest",
      quest = 3447,
      questName = "Secret of the Circle",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3444 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-1446",
      kind = "quest",
      quest = 1446,
      questName = "Jammal'an the Prophet",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "The Hinterlands", faction = "Neutral", npc = "Atal'ai Exile", npcId = 5598, x = 33.8, y = 75.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-alliance-3528",
      kind = "quest",
      quest = 3528,
      questName = "The God Hakkar",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 4787 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-sunken-temple-horde",
  name = "Sunken Temple",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-sunken-temple-horde-1424",
      kind = "quest",
      quest = 1424,
      questName = "Pool of Tears",
      purpose = "Sunken Temple quest; pick it up before you go in; starts the chain that ends with The Temple of Atal'Hakkar",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "Swamp of Sorrows", faction = "Horde", npc = "Fel'zerul", npcId = 1443, x = 47.9, y = 54.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-1445",
      kind = "quest",
      quest = 1445,
      questName = "The Temple of Atal'Hakkar",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 38, questsDone = { 1444 } },
      sources = {
        { type = "questgiver", zone = "Swamp of Sorrows", faction = "Horde", npc = "Fel'zerul", npcId = 1443, x = 47.9, y = 54.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-4146",
      kind = "quest",
      quest = 4146,
      questName = "Zapper Fuel",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 47, questsDone = { 4147 } },
      sources = {
        { type = "questgiver", zone = "The Barrens", faction = "Neutral", npc = "Liv Rizzlefix", npcId = 8496, x = 62.5, y = 38.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-3380",
      kind = "quest",
      quest = 3380,
      questName = "The Sunken Temple",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Horde", npc = "Witch Doctor Uzer'i", npcId = 8115, x = 74.4, y = 43.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-3444",
      kind = "quest",
      quest = 3444,
      questName = "The Stone Circle",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3380 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-3446",
      kind = "quest",
      quest = 3446,
      questName = "Into the Depths",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3444 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-3447",
      kind = "quest",
      quest = 3447,
      questName = "Secret of the Circle",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 46, questsDone = { 3444 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-1446",
      kind = "quest",
      quest = 1446,
      questName = "Jammal'an the Prophet",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 38 },
      sources = {
        { type = "questgiver", zone = "The Hinterlands", faction = "Neutral", npc = "Atal'ai Exile", npcId = 5598, x = 33.8, y = 75.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-sunken-temple-horde-3528",
      kind = "quest",
      quest = 3528,
      questName = "The God Hakkar",
      purpose = "Sunken Temple quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 4787 } },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yeh'kinya", npcId = 8579, x = 67.0, y = 22.4 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackrock-depths-alliance",
  name = "Blackrock Depths",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-blackrock-depths-alliance-4286",
      kind = "quest",
      quest = 4286,
      questName = "The Good Stuff",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Alliance", npc = "Oralius", npcId = 9177, x = 84.6, y = 68.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4262",
      kind = "quest",
      quest = 4262,
      questName = "Overmaster Pyron",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Alliance", npc = "Jalinda Sprig", npcId = 9561, x = 85.4, y = 70.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4263",
      kind = "quest",
      quest = 4263,
      questName = "Incendius!",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 4262 } },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Alliance", npc = "Jalinda Sprig", npcId = 9561, x = 85.4, y = 70.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-3702",
      kind = "quest",
      quest = 3702,
      questName = "The Smoldering Ruins of Thaurissan",
      purpose = "Blackrock Depths quest; pick it up before you go in; starts the chain that leads to Kharan Mighthammer",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Royal Historian Archesonus", npcId = 8879, x = 38.4, y = 55.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4341",
      kind = "quest",
      quest = 4341,
      questName = "Kharan Mighthammer",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50, questsDone = { 3701 } },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "King Magni Bronzebeard", npcId = 2784, x = 39.1, y = 56.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4128",
      kind = "quest",
      quest = 4128,
      questName = "Ragnar Thunderbrew",
      purpose = "Blackrock Depths quest; pick it up before you go in; leads to Hurley Blackbreath",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Blasted Lands", faction = "Alliance", npc = "Enohar Thunderbrew", npcId = 9540, x = 63.6, y = 20.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4126",
      kind = "quest",
      quest = 4126,
      questName = "Hurley Blackbreath",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50, questsDone = { 4128 } },
      sources = {
        { type = "questgiver", zone = "Dun Morogh", faction = "Alliance", npc = "Ragnar Thunderbrew", npcId = 1267, x = 46.8, y = 52.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-3801",
      kind = "quest",
      quest = 3801,
      questName = "Dark Iron Legacy",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Blackrock Mountain", faction = "Neutral", npc = "Franclorn Forgewright", npcId = 8888 },
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-3802",
      kind = "quest",
      quest = 3802,
      questName = "Dark Iron Legacy",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 3801 } },
      sources = {
        { type = "questgiver", zone = "Blackrock Mountain", faction = "Neutral", npc = "Franclorn Forgewright", npcId = 8888 },
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4324",
      kind = "quest",
      quest = 4324,
      questName = "Yuka Screwspigot",
      purpose = "Blackrock Depths quest; pick it up before you go in; leads to Ribbly Screwspigot",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yorba Screwspigot", npcId = 9706, x = 67.0, y = 24.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4136",
      kind = "quest",
      quest = 4136,
      questName = "Ribbly Screwspigot",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 4324 } },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Yuka Screwspigot", npcId = 9544, x = 66.1, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-alliance-4123",
      kind = "quest",
      quest = 4123,
      questName = "The Heart of the Mountain",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Maxwort Uberglint", npcId = 9536, x = 65.2, y = 23.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackrock-depths-horde",
  name = "Blackrock Depths",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-blackrock-depths-horde-4133",
      kind = "quest",
      quest = 4133,
      questName = "Vivian Lagrave",
      purpose = "Blackrock Depths quest; pick it up before you go in; leads to Lost Thunderbrew Recipe",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Apothecary Zinge", npcId = 5204, x = 50.1, y = 68.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4134",
      kind = "quest",
      quest = 4134,
      questName = "Lost Thunderbrew Recipe",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50, questsDone = { 4133 } },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Shadowmage Vivian Lagrave", npcId = 9078, x = 2.9, y = 47.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-3906",
      kind = "quest",
      quest = 3906,
      questName = "Disharmony of Flame",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Thunderheart", npcId = 9084, x = 3.3, y = 48.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-3907",
      kind = "quest",
      quest = 3907,
      questName = "Disharmony of Fire",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 3906 } },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Thunderheart", npcId = 9084, x = 3.3, y = 48.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-7201",
      kind = "quest",
      quest = 7201,
      questName = "The Last Element",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Shadowmage Vivian Lagrave", npcId = 9078, x = 2.9, y = 47.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-3981",
      kind = "quest",
      quest = 3981,
      questName = "Commander Gor'shak",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 3906 } },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Galamav the Marksman", npcId = 9081, x = 6.0, y = 47.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4081",
      kind = "quest",
      quest = 4081,
      questName = "KILL ON SIGHT: Dark Iron Dwarves",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "WANTED sign" },
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4082",
      kind = "quest",
      quest = 4082,
      questName = "KILL ON SIGHT: High Ranking Dark Iron Officials",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50, questsDone = { 4081 } },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "WANTED sign" },
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4061",
      kind = "quest",
      quest = 4061,
      questName = "The Rise of the Machines",
      purpose = "Blackrock Depths quest; pick it up before you go in; starts The Rise of the Machines chain",
      gates = { minLevel = 52 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Hierophant Theodora Mulvadania", npcId = 9079, x = 3.0, y = 47.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-3801",
      kind = "quest",
      quest = 3801,
      questName = "Dark Iron Legacy",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Blackrock Mountain", faction = "Neutral", npc = "Franclorn Forgewright", npcId = 8888 },
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-3802",
      kind = "quest",
      quest = 3802,
      questName = "Dark Iron Legacy",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 3801 } },
      sources = {
        { type = "questgiver", zone = "Blackrock Mountain", faction = "Neutral", npc = "Franclorn Forgewright", npcId = 8888 },
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4324",
      kind = "quest",
      quest = 4324,
      questName = "Yuka Screwspigot",
      purpose = "Blackrock Depths quest; pick it up before you go in; leads to Ribbly Screwspigot",
      gates = { minLevel = 48 },
      sources = {
        { type = "questgiver", zone = "Tanaris", faction = "Neutral", npc = "Yorba Screwspigot", npcId = 9706, x = 67.0, y = 24.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4136",
      kind = "quest",
      quest = 4136,
      questName = "Ribbly Screwspigot",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 4324 } },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Yuka Screwspigot", npcId = 9544, x = 66.1, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-depths-horde-4123",
      kind = "quest",
      quest = 4123,
      questName = "The Heart of the Mountain",
      purpose = "Blackrock Depths quest; pick it up before you go in",
      gates = { minLevel = 50 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Maxwort Uberglint", npcId = 9536, x = 65.2, y = 23.9 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackrock-spire-alliance",
  name = "Blackrock Spire",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-blackrock-spire-alliance-4701",
      kind = "quest",
      quest = 4701,
      questName = "Put Her Down",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Alliance", npc = "Helendis Riverhorn", npcId = 9562, x = 85.8, y = 69.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4764",
      kind = "quest",
      quest = 4764,
      questName = "Doomrigger's Clasp",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Alliance", npc = "Mayara Brightwing", npcId = 9565, x = 84.8, y = 69.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4729",
      kind = "quest",
      quest = 4729,
      questName = "Kibler's Exotic Pets",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Kibler", npcId = 10260, x = 65.9, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4862",
      kind = "quest",
      quest = 4862,
      questName = "En-Ay-Es-Tee-Why",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Kibler", npcId = 10260, x = 65.9, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4866",
      kind = "quest",
      quest = 4866,
      questName = "Mother's Milk",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Ragged John", npcId = 9563, x = 65.0, y = 23.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4734",
      kind = "quest",
      quest = 4734,
      questName = "Egg Freezing",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Tinkee Steamboil", npcId = 10267, x = 65.2, y = 24.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-alliance-4735",
      kind = "quest",
      quest = 4735,
      questName = "Egg Collection",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57, questsDone = { 4734 } },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Tinkee Steamboil", npcId = 10267, x = 65.2, y = 24.0 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackrock-spire-horde",
  name = "Blackrock Spire",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-blackrock-spire-horde-4903",
      kind = "quest",
      quest = 4903,
      questName = "Warlord's Command",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Warlord Goretooth", npcId = 9077, x = 5.8, y = 47.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4981",
      kind = "quest",
      quest = 4981,
      questName = "Operative Bijou",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Lexlort", npcId = 9080, x = 5.9, y = 47.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4724",
      kind = "quest",
      quest = 4724,
      questName = "The Pack Mistress",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Galamav the Marksman", npcId = 9081, x = 6.0, y = 47.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4768",
      kind = "quest",
      quest = 4768,
      questName = "The Darkstone Tablet",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57 },
      sources = {
        { type = "questgiver", zone = "Badlands", faction = "Horde", npc = "Shadowmage Vivian Lagrave", npcId = 9078, x = 2.9, y = 47.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4729",
      kind = "quest",
      quest = 4729,
      questName = "Kibler's Exotic Pets",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Kibler", npcId = 10260, x = 65.9, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4862",
      kind = "quest",
      quest = 4862,
      questName = "En-Ay-Es-Tee-Why",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Kibler", npcId = 10260, x = 65.9, y = 21.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4866",
      kind = "quest",
      quest = 4866,
      questName = "Mother's Milk",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Ragged John", npcId = 9563, x = 65.0, y = 23.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4734",
      kind = "quest",
      quest = 4734,
      questName = "Egg Freezing",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57 },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Tinkee Steamboil", npcId = 10267, x = 65.2, y = 24.0 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackrock-spire-horde-4735",
      kind = "quest",
      quest = 4735,
      questName = "Egg Collection",
      purpose = "Blackrock Spire quest; pick it up before you go in",
      gates = { minLevel = 57, questsDone = { 4734 } },
      sources = {
        { type = "questgiver", zone = "Burning Steppes", faction = "Neutral", npc = "Tinkee Steamboil", npcId = 10267, x = 65.2, y = 24.0 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-dire-maul-alliance",
  name = "Dire Maul",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-dire-maul-alliance-7488",
      kind = "quest",
      quest = 7488,
      questName = "Lethtendris's Web",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Alliance", npc = "Latronicus Moonspear", npcId = 7877, x = 30.4, y = 46.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-alliance-7482",
      kind = "quest",
      quest = 7482,
      questName = "Elven Legends",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Alliance", npc = "Scholar Runethorn", npcId = 14374, x = 31.6, y = 43.5 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-alliance-7441",
      kind = "quest",
      quest = 7441,
      questName = "Pusillin and the Elder Azj'Tordin",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Neutral", npc = "Azj'Tordin", npcId = 14355, x = 76.9, y = 37.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-alliance-5527",
      kind = "quest",
      quest = 5527,
      questName = "A Reliquary of Purity",
      purpose = "Dire Maul quest; pick it up before you go in; unlocks Shards of the Felvine",
      gates = { minLevel = 56 },
      sources = {
        { type = "questgiver", zone = "Moonglade", faction = "Neutral", npc = "Rabine Saturna", npcId = 11801, x = 51.7, y = 45.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-alliance-5526",
      kind = "quest",
      quest = 5526,
      questName = "Shards of the Felvine",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 56, questsDone = { 5527 } },
      sources = {
        { type = "questgiver", zone = "Moonglade", faction = "Neutral", npc = "Rabine Saturna", npcId = 11801, x = 51.7, y = 45.1 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-dire-maul-horde",
  name = "Dire Maul",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-dire-maul-horde-7489",
      kind = "quest",
      quest = 7489,
      questName = "Lethtendris's Web",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Horde", npc = "Talo Thornhoof", npcId = 7776, x = 76.2, y = 43.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-horde-7481",
      kind = "quest",
      quest = 7481,
      questName = "Elven Legends",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Horde", npc = "Sage Korolusk", npcId = 14373, x = 75.2, y = 43.8 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-horde-7441",
      kind = "quest",
      quest = 7441,
      questName = "Pusillin and the Elder Azj'Tordin",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 54 },
      sources = {
        { type = "questgiver", zone = "Feralas", faction = "Neutral", npc = "Azj'Tordin", npcId = 14355, x = 76.9, y = 37.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-horde-5527",
      kind = "quest",
      quest = 5527,
      questName = "A Reliquary of Purity",
      purpose = "Dire Maul quest; pick it up before you go in; unlocks Shards of the Felvine",
      gates = { minLevel = 56 },
      sources = {
        { type = "questgiver", zone = "Moonglade", faction = "Neutral", npc = "Rabine Saturna", npcId = 11801, x = 51.7, y = 45.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-dire-maul-horde-5526",
      kind = "quest",
      quest = 5526,
      questName = "Shards of the Felvine",
      purpose = "Dire Maul quest; pick it up before you go in",
      gates = { minLevel = 56, questsDone = { 5527 } },
      sources = {
        { type = "questgiver", zone = "Moonglade", faction = "Neutral", npc = "Rabine Saturna", npcId = 11801, x = 51.7, y = 45.1 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-scholomance-alliance",
  name = "Scholomance",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-scholomance-alliance-5343",
      kind = "quest",
      quest = 5343,
      questName = "Barov Family Fortune",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 52 },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Alliance", npc = "Weldon Barov", npcId = 11023, x = 43.5, y = 83.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-alliance-5529",
      kind = "quest",
      quest = 5529,
      questName = "Plagued Hatchlings",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-scholomance-alliance-5382",
      kind = "quest",
      quest = 5382,
      questName = "Doctor Theolen Krastinov, the Butcher",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-alliance-5515",
      kind = "quest",
      quest = 5515,
      questName = "Krastinov's Bag of Horrors",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5382 } },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-alliance-5384",
      kind = "quest",
      quest = 5384,
      questName = "Kirtonos the Herald",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5515 } },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-scholomance-horde",
  name = "Scholomance",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-scholomance-horde-5341",
      kind = "quest",
      quest = 5341,
      questName = "Barov Family Fortune",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 52 },
      sources = {
        { type = "questgiver", zone = "Tirisfal Glades", faction = "Horde", npc = "Alexi Barov", npcId = 11022, x = 83.1, y = 71.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-horde-5529",
      kind = "quest",
      quest = 5529,
      questName = "Plagued Hatchlings",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-scholomance-horde-5382",
      kind = "quest",
      quest = 5382,
      questName = "Doctor Theolen Krastinov, the Butcher",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-horde-5515",
      kind = "quest",
      quest = 5515,
      questName = "Krastinov's Bag of Horrors",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5382 } },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-scholomance-horde-5384",
      kind = "quest",
      quest = 5384,
      questName = "Kirtonos the Herald",
      purpose = "Scholomance quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5515 } },
      sources = {
        { type = "questgiver", zone = "Western Plaguelands", faction = "Neutral", npc = "Eva Sarkhoff", npcId = 11216, x = 70.2, y = 73.7 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-stratholme-alliance",
  name = "Stratholme",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-stratholme-alliance-5214",
      kind = "quest",
      quest = 5214,
      questName = "The Great Ezra Grimm",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Smokey LaRue", npcId = 11033, x = 70.9, y = 48.4 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5251",
      kind = "quest",
      quest = 5251,
      questName = "The Archivist",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Duke Nicholas Zverenhoff", npcId = 11039, x = 71.6, y = 50.1 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5281",
      kind = "quest",
      quest = 5281,
      questName = "The Restless Souls",
      purpose = "Stratholme quest; pick it up before you go in; leads to Egan's The Restless Souls",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Caretaker Alen", npcId = 11038, x = 69.9, y = 53.7 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5282",
      kind = "quest",
      quest = 5282,
      questName = "The Restless Souls",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5281 } },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Egan", npcId = 11140, x = 11.4, y = 26.6 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5212",
      kind = "quest",
      quest = 5212,
      questName = "The Flesh Does Not Lie",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5213",
      kind = "quest",
      quest = 5213,
      questName = "The Active Agent",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5212 } },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-alliance-5243",
      kind = "quest",
      quest = 5243,
      questName = "Houses of the Holy",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Leonid Barthalomew the Revered", npcId = 11036, x = 71.9, y = 48.3 }, -- coords: ForeverDB
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-stratholme-horde",
  name = "Stratholme",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-stratholme-horde-5214",
      kind = "quest",
      quest = 5214,
      questName = "The Great Ezra Grimm",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Smokey LaRue", npcId = 11033, x = 70.9, y = 48.4 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5251",
      kind = "quest",
      quest = 5251,
      questName = "The Archivist",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Duke Nicholas Zverenhoff", npcId = 11039, x = 71.6, y = 50.1 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5281",
      kind = "quest",
      quest = 5281,
      questName = "The Restless Souls",
      purpose = "Stratholme quest; pick it up before you go in; leads to Egan's The Restless Souls",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Caretaker Alen", npcId = 11038, x = 69.9, y = 53.7 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5282",
      kind = "quest",
      quest = 5282,
      questName = "The Restless Souls",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5281 } },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Egan", npcId = 11140, x = 11.4, y = 26.6 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5212",
      kind = "quest",
      quest = 5212,
      questName = "The Flesh Does Not Lie",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5213",
      kind = "quest",
      quest = 5213,
      questName = "The Active Agent",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55, questsDone = { 5212 } },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Betina Bigglezink", npcId = 11035, x = 71.7, y = 49.9 }, -- coords: ForeverDB
      },
    },
    {
      id = "dungeons-stratholme-horde-5243",
      kind = "quest",
      quest = 5243,
      questName = "Houses of the Holy",
      purpose = "Stratholme quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Leonid Barthalomew the Revered", npcId = 11036, x = 71.9, y = 48.3 }, -- coords: ForeverDB
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-hall-of-thanes-alliance",
  name = "Hall of Thanes",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-hall-of-thanes-alliance-96403",
      kind = "quest",
      quest = 96403,
      questName = "Important Heirlooms",
      purpose = "Hall of Thanes quest; pick it up before you go in",
      gates = { minLevel = 10 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Thom Filch" },
      },
    },
    {
      id = "dungeons-hall-of-thanes-alliance-96393",
      kind = "quest",
      quest = 96393,
      questName = "Old Ironforge Incursion",
      purpose = "Hall of Thanes quest; pick it up before you go in",
      gates = { minLevel = 9, questsDone = { 96390 } },
      sources = {
        { type = "questgiver", zone = "Dun Morogh", faction = "Alliance", npc = "Earthseer Farsen" },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-ruins-of-lordaeron-horde",
  name = "Ruins of Lordaeron",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-ruins-of-lordaeron-horde-92421",
      kind = "quest",
      quest = 92421,
      questName = "Light's Justice",
      purpose = "Ruins of Lordaeron quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Morbin Lightbane" },
      },
    },
    {
      id = "dungeons-ruins-of-lordaeron-horde-95216",
      kind = "quest",
      quest = 95216,
      questName = "The New Plague",
      purpose = "Ruins of Lordaeron quest; pick it up before you go in",
      gates = { minLevel = 16, questsDone = { 447, 450, 451 } },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Theodore Griffs" },
      },
    },
    {
      id = "dungeons-ruins-of-lordaeron-horde-92422",
      kind = "quest",
      quest = 92422,
      questName = "The Wrath of Rath'mael",
      purpose = "Ruins of Lordaeron quest; pick it up before you go in; after Rear Guard Patrol",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "Tirisfal Glades", faction = "Horde", npc = "Deathguard Kristof" },
      },
    },
    {
      id = "dungeons-ruins-of-lordaeron-horde-92401",
      kind = "quest",
      quest = 92401,
      questName = "A Frightened Request",
      purpose = "Ruins of Lordaeron quest; pick it up before you go in",
      gates = { minLevel = 15 },
      sources = {
        { type = "questgiver", zone = "Silverpine Forest", faction = "Horde", npc = "Tabetha Heartweaver" },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-excavation-site-wetlands-alliance",
  name = "Excavation Site: Wetlands",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-excavation-site-wetlands-alliance-95772",
      kind = "quest",
      quest = 95772,
      questName = "Songblade Search",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26 },
      sources = {
        { type = "questgiver", zone = "Redridge Mountains", faction = "Alliance", npc = "Dorin Songblade", x = 25.6, y = 46.6 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-excavation-site-wetlands-alliance-95647",
      kind = "quest",
      quest = 95647,
      questName = "Lost in the Thicket Things",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26 },
      sources = {
        { type = "questgiver", zone = "Wetlands", faction = "Alliance", npc = "Caitlin Grassman", x = 11.9, y = 58.8 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-excavation-site-wetlands-alliance-98815",
      kind = "quest",
      quest = 98815,
      questName = "Highland Hides",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26, questsDone = { 484 } },
      sources = {
        { type = "questgiver", zone = "Wetlands", faction = "Alliance", npc = "James Halloran", x = 8.6, y = 55.7 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-excavation-site-wetlands-alliance-95646",
      kind = "quest",
      quest = 95646,
      questName = "Horrors in the Highland",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26, questsDone = { 275, 276, 277 } },
      sources = {
        { type = "questgiver", zone = "Wetlands", faction = "Alliance", npc = "Rethiel the Greenwarden", x = 56.3, y = 40.3 }, -- coords: Forever guide
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-excavation-site-wetlands-horde",
  name = "Excavation Site: Wetlands",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-excavation-site-wetlands-horde-95697",
      kind = "quest",
      quest = 95697,
      questName = "Changing Tastes",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26 },
      sources = {
        { type = "questgiver", zone = "Orgrimmar", faction = "Horde", npc = "Borstan", x = 57.3, y = 53.3 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-excavation-site-wetlands-horde-95682",
      kind = "quest",
      quest = 95682,
      questName = "Open the Maw",
      purpose = "Excavation Site: Wetlands quest; pick it up before you go in",
      gates = { minLevel = 26, questsDone = { 95663 } },
      sources = {
        { type = "questgiver", zone = "Wetlands", faction = "Horde", npc = "Deathstalker Agent", x = 51.4, y = 59.2 }, -- coords: Forever guide
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-city-of-dalaran-alliance",
  name = "City of Dalaran",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-city-of-dalaran-alliance-92489",
      kind = "quest",
      quest = 92489,
      questName = "Power Overwhelming",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "High Sorcerer Andromath", x = 48.9, y = 87.7 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-city-of-dalaran-alliance-92456",
      kind = "quest",
      quest = 92456,
      questName = "A Green Sample",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Shylamiir", x = 31.4, y = 63.0 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-city-of-dalaran-alliance-92432",
      kind = "quest",
      quest = 92432,
      questName = "An Alarming Request",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Alliance", npc = "Emissary Jaques", x = 48.3, y = 60.1 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-city-of-dalaran-alliance-92457",
      kind = "quest",
      quest = 92457,
      questName = "Starving Arcane",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 92432 } },
      sources = {
        { type = "questgiver", zone = "Silverpine Forest", faction = "Alliance", npc = "Image of Archmage Modera", x = 68.5, y = 45.1 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-city-of-dalaran-alliance-92458",
      kind = "quest",
      quest = 92458,
      questName = "Heart of Disruption",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 92432 } },
      sources = {
        { type = "questgiver", zone = "Silverpine Forest", faction = "Alliance", npc = "Image of Archmage Modera", x = 68.5, y = 45.1 }, -- coords: Forever guide
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-city-of-dalaran-horde",
  name = "City of Dalaran",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-city-of-dalaran-horde-544",
      kind = "quest",
      quest = 544,
      questName = "Prison Break In",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Horde", npc = "Magus Wordeen Voidglare", npcId = 2410, x = 61.6, y = 20.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-city-of-dalaran-horde-545",
      kind = "quest",
      quest = 545,
      questName = "Dalaran Patrols",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 544 } },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Horde", npc = "Magus Wordeen Voidglare", npcId = 2410, x = 61.6, y = 20.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-city-of-dalaran-horde-556",
      kind = "quest",
      quest = 556,
      questName = "Stone Tokens",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Horde", npc = "Keeper Bel'varil", npcId = 2437, x = 61.5, y = 20.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-city-of-dalaran-horde-96988",
      kind = "quest",
      quest = 96988,
      questName = "Source of Power",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Doctor Martin Felben", x = 46.4, y = 74.3 }, -- coords: Forever guide
      },
    },
    {
      id = "dungeons-city-of-dalaran-horde-96986",
      kind = "quest",
      quest = 96986,
      questName = "The Grave Knight",
      purpose = "City of Dalaran quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Horde", npc = "Melisara", x = 62.6, y = 20.6 }, -- coords: Forever guide
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-drowned-city-alliance",
  name = "The Drowned City",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-drowned-city-alliance-97130",
      kind = "quest",
      quest = 97130,
      questName = "Ancient Gurubashi Secrets",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Alterac Mountains", faction = "Alliance", npc = "Archmage Timear", npcId = 31439 },
      },
    },
    {
      id = "dungeons-drowned-city-alliance-95788",
      kind = "quest",
      quest = 95788,
      questName = "Magics of the Drowned City",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 203, 204, 205, 95786 } },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Alliance", npc = "Loremaster Dibbs", npcId = 2277, x = 50.6, y = 57.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-alliance-95787",
      kind = "quest",
      quest = 95787,
      questName = "Take Two With Water",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 203, 204, 205 } },
      sources = {
        { type = "questgiver", zone = "Hillsbrad Foothills", faction = "Alliance", npc = "Loremaster Dibbs", npcId = 2277, x = 50.6, y = 57.1 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-alliance-95789",
      kind = "quest",
      quest = 95789,
      questName = "Shady Saltseers",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Neutral", npc = "Krazek", npcId = 773, x = 26.9, y = 77.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-alliance-95791",
      kind = "quest",
      quest = 95791,
      questName = "The Saltseer Captain",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Neutral", npc = "Krazek", npcId = 773, x = 26.9, y = 77.2 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-drowned-city-horde",
  name = "The Drowned City",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-drowned-city-horde-96774",
      kind = "quest",
      quest = 96774,
      questName = "Ancient Gurubashi Idol",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 30 },
      sources = {
        { type = "questgiver", zone = "Mulgore", faction = "Horde", npc = "Mazu'kon", npcId = 264074 },
      },
    },
    {
      id = "dungeons-drowned-city-horde-95775",
      kind = "quest",
      quest = 95775,
      questName = "The Drowned City",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 629, 95748, 95770 } },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Horde", npc = "Kin'weelay", npcId = 2519, x = 32.3, y = 27.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-horde-95776",
      kind = "quest",
      quest = 95776,
      questName = "The Only Good Brinescale...",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 30, questsDone = { 629, 95773 } },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Horde", npc = "Commander Aggro'gosh", npcId = 2464, x = 32.2, y = 28.9 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-horde-95789",
      kind = "quest",
      quest = 95789,
      questName = "Shady Saltseers",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Neutral", npc = "Krazek", npcId = 773, x = 26.9, y = 77.2 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-drowned-city-horde-95791",
      kind = "quest",
      quest = 95791,
      questName = "The Saltseer Captain",
      purpose = "The Drowned City quest; pick it up before you go in",
      gates = { minLevel = 34 },
      sources = {
        { type = "questgiver", zone = "Stranglethorn Vale", faction = "Neutral", npc = "Krazek", npcId = 773, x = 26.9, y = 77.2 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-kroldok-stronghold-alliance",
  name = "Krol'Dok Stronghold",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-kroldok-stronghold-alliance-94982",
      kind = "quest",
      quest = 94982,
      questName = "Eye of Mugg",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 94890, 94891 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Alliance", npc = "Demar Brant", npcId = 257558 },
      },
    },
    {
      id = "dungeons-kroldok-stronghold-alliance-94984",
      kind = "quest",
      quest = 94984,
      questName = "Tome of Twilight",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 39, questsDone = { 94879, 94881, 94907 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Alliance", npc = "Ashe Amberhall", npcId = 257591 },
      },
    },
    {
      id = "dungeons-kroldok-stronghold-alliance-94983",
      kind = "quest",
      quest = 94983,
      questName = "Twilight Mementos",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 38, questsDone = { 94890 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Alliance", npc = "Sergeant Riftan", npcId = 258023 },
      },
    },
    {
      id = "dungeons-kroldok-stronghold-alliance-96771",
      kind = "quest",
      quest = 96771,
      questName = "Vengeance of the Highborne",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 37 },
      sources = {
        { type = "questgiver", zone = "Alterac Mountains", faction = "Alliance", npc = "Ranath Nightstride", npcId = 268425 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-kroldok-stronghold-horde",
  name = "Krol'Dok Stronghold",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-kroldok-stronghold-horde-94975",
      kind = "quest",
      quest = 94975,
      questName = "A Token of Vengeance",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 38, questsDone = { 94768 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Horde", npc = "Da'grosh", npcId = 258570 },
      },
    },
    {
      id = "dungeons-kroldok-stronghold-horde-94968",
      kind = "quest",
      quest = 94968,
      questName = "Eye of Mugg",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 40, questsDone = { 94768, 95278 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Horde", npc = "Krom'rosh", npcId = 256418 },
      },
    },
    {
      id = "dungeons-kroldok-stronghold-horde-94972",
      kind = "quest",
      quest = 94972,
      questName = "Tome of Twilight",
      purpose = "Krol'Dok Stronghold quest; pick it up before you go in",
      gates = { minLevel = 39, questsDone = { 94768, 95278 } },
      sources = {
        { type = "questgiver", zone = "Riverglades", faction = "Horde", npc = "Tran'gul", npcId = 256710 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackmaw-hold-alliance",
  name = "Blackmaw Hold",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-blackmaw-hold-alliance-97173",
      kind = "quest",
      quest = 97173,
      questName = "Blackmaw Magic",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 52 },
      sources = {
        { type = "questgiver", zone = "Alterac Mountains", faction = "Alliance", npc = "Archmage Timear", npcId = 31439 },
      },
    },
    {
      id = "dungeons-blackmaw-hold-alliance-92344",
      kind = "quest",
      quest = 92344,
      questName = "Get to the Roots of It",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 45, questsDone = { 92345 } },
      sources = {
        { type = "questgiver", zone = "Darnassus", faction = "Alliance", npc = "Mathrengyl Bearwalker", npcId = 4217, x = 35.4, y = 8.4 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackmaw-hold-alliance-96246",
      kind = "quest",
      quest = 96246,
      questName = "Blackmaw Pouches",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Ekkal", npcId = 235903 },
      },
    },
    {
      id = "dungeons-blackmaw-hold-alliance-92069",
      kind = "quest",
      quest = 92069,
      questName = "Claws That Rend, Tusks that Gore",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 45 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Ogtinc", npcId = 8405, x = 42.4, y = 42.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackmaw-hold-alliance-92066",
      kind = "quest",
      quest = 92066,
      questName = "The Twin Bears",
      purpose = "Blackmaw Hold quest; pick it up before you go in; needs Neutral with Timbermaw Hold",
      gates = { minLevel = 47 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Lorekeeper Nok", npcId = 249853 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-blackmaw-hold-horde",
  name = "Blackmaw Hold",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-blackmaw-hold-horde-97198",
      kind = "quest",
      quest = 97198,
      questName = "Blackmaw Magic",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 52 },
      sources = {
        { type = "questgiver", zone = "Mulgore", faction = "Horde", npc = "Muln Earthfury", npcId = 259118 },
      },
    },
    {
      id = "dungeons-blackmaw-hold-horde-92343",
      kind = "quest",
      quest = 92343,
      questName = "Get to the Roots of It",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 45, questsDone = { 92346 } },
      sources = {
        { type = "questgiver", zone = "Thunder Bluff", faction = "Horde", npc = "Nara Wildmane", npcId = 5770, x = 75.7, y = 31.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackmaw-hold-horde-96246",
      kind = "quest",
      quest = 96246,
      questName = "Blackmaw Pouches",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Ekkal", npcId = 235903 },
      },
    },
    {
      id = "dungeons-blackmaw-hold-horde-92069",
      kind = "quest",
      quest = 92069,
      questName = "Claws That Rend, Tusks that Gore",
      purpose = "Blackmaw Hold quest; pick it up before you go in",
      gates = { minLevel = 45 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Ogtinc", npcId = 8405, x = 42.4, y = 42.6 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-blackmaw-hold-horde-92066",
      kind = "quest",
      quest = 92066,
      questName = "The Twin Bears",
      purpose = "Blackmaw Hold quest; pick it up before you go in; needs Neutral with Timbermaw Hold",
      gates = { minLevel = 47 },
      sources = {
        { type = "questgiver", zone = "Azshara", faction = "Neutral", npc = "Lorekeeper Nok", npcId = 249853 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-alcaz-island-prison-alliance",
  name = "Alcaz Island Prison",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-alcaz-island-prison-alliance-96381",
      kind = "quest",
      quest = 96381,
      questName = "A Bit of Wet Work",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 95198 } },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Alliance", npc = "Sully McCleary", npcId = 260271 },
      },
    },
    {
      id = "dungeons-alcaz-island-prison-alliance-95262",
      kind = "quest",
      quest = 95262,
      questName = "The Secret Prison",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 95198 } },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Alliance", npc = "Sully McCleary", npcId = 260271 },
      },
    },
    {
      id = "dungeons-alcaz-island-prison-alliance-96772",
      kind = "quest",
      quest = 96772,
      questName = "The Dragon's Journal",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 46 },
      sources = {
        { type = "questgiver", zone = "Alterac Mountains", faction = "Alliance", npc = "Archmage Lan'dalock", npcId = 20735 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-alcaz-island-prison-horde",
  name = "Alcaz Island Prison",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-alcaz-island-prison-horde-96332",
      kind = "quest",
      quest = 96332,
      questName = "A Little Payback",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 95285 } },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Horde", npc = "Sergeant Ulka", npcId = 260383 },
      },
    },
    {
      id = "dungeons-alcaz-island-prison-horde-96334",
      kind = "quest",
      quest = 96334,
      questName = "Blood Red Bandanas",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 95285 } },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Horde", npc = "Sergeant Ulka", npcId = 260383 },
      },
    },
    {
      id = "dungeons-alcaz-island-prison-horde-95309",
      kind = "quest",
      quest = 95309,
      questName = "No Orc Left Behind",
      purpose = "Alcaz Island Prison quest; pick it up before you go in",
      gates = { minLevel = 48, questsDone = { 95285 } },
      sources = {
        { type = "questgiver", zone = "Dustwallow Marsh", faction = "Horde", npc = "Sergeant Ulka", npcId = 260383 },
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-shapers-terrace-alliance",
  name = "Shaper's Terrace",
  group = "Dungeons",
  suggestWhen = { faction = "Alliance" },
  requirements = {
    {
      id = "dungeons-shapers-terrace-alliance-95925",
      kind = "quest",
      quest = 95925,
      questName = "Mapping the Way Forward",
      purpose = "Shaper's Terrace quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Curator Thorius", npcId = 8256, x = 71.5, y = 15.7 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-shapers-terrace-alliance-95924",
      kind = "quest",
      quest = 95924,
      questName = "Panic at the Digsite",
      purpose = "Shaper's Terrace quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Ironforge", faction = "Alliance", npc = "Curator Thorius", npcId = 8256, x = 71.5, y = 15.7 }, -- coords: Classic
      },
    },
  },
}

goals[#goals + 1] = {
  id = "dungeons-shapers-terrace-horde",
  name = "Shaper's Terrace",
  group = "Dungeons",
  suggestWhen = { faction = "Horde" },
  requirements = {
    {
      id = "dungeons-shapers-terrace-horde-95928",
      kind = "quest",
      quest = 95928,
      questName = "Crystalline Elements",
      purpose = "Shaper's Terrace quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Mulgore", faction = "Horde", npc = "Mayena Earthseeker", npcId = 263445 },
      },
    },
    {
      id = "dungeons-shapers-terrace-horde-97049",
      kind = "quest",
      quest = 97049,
      questName = "Essence of Seeping Slimes",
      purpose = "Shaper's Terrace quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Chemist Fuely", npcId = 10136, x = 47.5, y = 73.3 }, -- coords: Classic
      },
    },
    {
      id = "dungeons-shapers-terrace-horde-95926",
      kind = "quest",
      quest = 95926,
      questName = "The Dark Crystal",
      purpose = "Shaper's Terrace quest; pick it up before you go in",
      gates = { minLevel = 55 },
      sources = {
        { type = "questgiver", zone = "Undercity", faction = "Horde", npc = "Master Apothecary Faranell", npcId = 2055, x = 48.8, y = 69.3 }, -- coords: Classic
      },
    },
  },
}
ns.Data.addSet({
  name = "Dungeons",
  -- Not checked in Forever yet. Replace with the client version (e.g.
  -- "1.60.1") once every entry is checked; unchecked data doesn't ship.
  clientVersion = "UNVERIFIED-draft",
  goals = goals,
})
