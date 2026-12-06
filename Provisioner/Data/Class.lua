-- Curated data: class Goals (both factions).
--
-- DRAFT, NOT CHECKED IN FOREVER. clientVersion is "UNVERIFIED-draft" until
-- Daniel checks every entry in game; the PR for #17 lists what to check.
--
-- Shape choices:
--   * A class ability that a quest chain grants is a training Requirement,
--     Done by the spell it teaches (spellKnown). Its Sources are the quest
--     givers that start the chain. Where each race has its own quest and
--     the spell is the same, Done-by-spell works for every race; where it
--     differs (priest racials, shaman totem givers) the Requirement or Goal
--     carries a race gate (UnitRace's file token).
--   * A chain with one clean start for the faction also gets a quest pickup
--     Requirement, so the quest giver line shows on that NPC.
--   * Items a chain consumes are item Requirements, Done when the quest that
--     takes them is turned in. They carry no level gate, so tooltips and the
--     keep warning protect them early (don't sell Black Dragonscale at 45).
--
-- Where each value came from (see the PR checklist):
--   [F]  Forever source: method.gg's WoW Forever class quest list (quest ids),
--        lfcarry's WoW Forever Dreadsteed guide, Destructoid's WoW Forever
--        paladin mount guide, warcraft.wiki.gg pages tagged Forever.
--   [C]  Classic Era source or memory: warcraft.wiki.gg Classic quest pages,
--        Warcraft Tavern / Icy Veins Classic guides. Needs an in-game check.
-- Every spell id, item id and NPC location below is [C] unless marked [F].

local _, ns = ...

local goals = {}

local function questgiver(zone, faction, npc, x, y)
  return { type = "questgiver", zone = zone, faction = faction, npc = npc, x = x, y = y }
end

local function drop(note)
  return { type = "drop", note = note }
end

---------------------------------------------------------------------------
-- Warlock
---------------------------------------------------------------------------

local WARLOCK = "WARLOCK"

-- Voidwalker, Succubus: each faction's city warlock hub starts the chain.
-- Classic: Gakin the Darkbinder (Stormwind, Mage Quarter); Carendin Halgar
-- (Undercity, Magic Quarter); Gan'rul Bloodeye (Orgrimmar, Cleft of Shadow).
local warlockCityGivers = {
  questgiver("Stormwind City", "Alliance", "Gakin the Darkbinder"),
  questgiver("Undercity", "Horde", "Carendin Halgar"),
  questgiver("Orgrimmar", "Horde", "Gan'rul Bloodeye"),
}

goals[#goals + 1] = {
  id = "class-warlock-voidwalker",
  name = "Summon Voidwalker",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-voidwalker-spell",
      kind = "training",
      trainingName = "Summon Voidwalker",
      doneWhen = { spellKnown = 697 }, -- [C]
      purpose = "Level 10 warlock quest (Gakin's Summons [F] 1685 / Halgar's Summons [F] 1478 / Gan'rul's Summons [F] 1506)",
      gates = { class = WARLOCK, minLevel = 10 },
      sources = warlockCityGivers,
    },
  },
}

goals[#goals + 1] = {
  id = "class-warlock-succubus",
  name = "Summon Succubus",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-succubus-spell",
      kind = "training",
      trainingName = "Summon Succubus",
      doneWhen = { spellKnown = 712 }, -- [C]
      purpose = "Level 20 warlock quest Devourer of Souls ([F] 1716 Alliance / 1472 Horde)",
      gates = { class = WARLOCK, minLevel = 20 },
      sources = warlockCityGivers,
    },
  },
}

goals[#goals + 1] = {
  id = "class-warlock-felhunter",
  name = "Summon Felhunter",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-felhunter-spell",
      kind = "training",
      trainingName = "Summon Felhunter",
      doneWhen = { spellKnown = 691 }, -- [C]
      purpose = "Level 30 warlock quest (Seeking Strahad [F] 1798 / The Binding [F] 1795), via Strahad Farsan in Ratchet",
      gates = { class = WARLOCK, minLevel = 30 },
      sources = {
        questgiver("The Barrens", "Neutral", "Strahad Farsan"), -- Ratchet
      },
    },
  },
}

goals[#goals + 1] = {
  id = "class-warlock-felsteed",
  name = "Felsteed",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-felsteed-spell",
      kind = "training",
      trainingName = "Summon Felsteed",
      doneWhen = { spellKnown = 5784 }, -- [C]
      -- [F] In Forever the Felsteed is a level 40 quest, "Summon Felsteed"
      -- (4490), with one version per capital (Stormwind, Ironforge,
      -- Orgrimmar, Undercity per warcraft.wiki.gg). Giver NPCs unconfirmed:
      -- the city warlock hubs are a guess.
      purpose = "Level 40 warlock quest Summon Felsteed (also teaches Apprentice Riding)",
      gates = { class = WARLOCK, minLevel = 40 },
      sources = warlockCityGivers,
    },
  },
}

goals[#goals + 1] = {
  id = "class-warlock-inferno",
  name = "Inferno",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-inferno-spell",
      kind = "training",
      trainingName = "Inferno",
      doneWhen = { spellKnown = 1122 }, -- [C]
      purpose = "Level 50 warlock quest What Niby Commands ([F] 7601)",
      gates = { class = WARLOCK, minLevel = 50 },
      sources = {
        questgiver("Felwood", "Neutral", "Niby the Almighty"),
      },
    },
  },
}

goals[#goals + 1] = {
  id = "class-warlock-dreadsteed",
  name = "Dreadsteed",
  group = "Class",
  suggestWhen = { class = WARLOCK },
  requirements = {
    {
      id = "class-warlock-dreadsteed-pickup",
      kind = "quest",
      quest = 7562, -- [F] Mor'zul Bloodbringer
      questName = "Mor'zul Bloodbringer",
      purpose = "Starts the Dreadsteed chain",
      gates = { class = WARLOCK, minLevel = 60 },
      sources = {
        -- [F] coordinates from lfcarry's WoW Forever Dreadsteed guide.
        questgiver("Burning Steppes", "Neutral", "Mor'zul Bloodbringer", 12.6, 31.6),
      },
    },
    {
      id = "class-warlock-dreadsteed-shadow-elixir",
      kind = "item",
      item = 9264, -- [C] Elixir of Shadow Power
      itemName = "Elixir of Shadow Power",
      -- [C] warcraft.wiki.gg quest page says 2; Icy Veins and lfcarry say 10.
      quantity = 2,
      purpose = "Bell of Dethmoora, Dreadsteed chain",
      doneWhen = { questTurnedIn = 7626 }, -- [C] Bell of Dethmoora
      gates = { class = WARLOCK },
      sources = { drop("Alchemy, or the Auction House") },
    },
    {
      id = "class-warlock-dreadsteed-dark-iron-ore",
      kind = "item",
      item = 11370, -- [C] Dark Iron Ore
      itemName = "Dark Iron Ore",
      quantity = 25,
      purpose = "Wheel of the Black March, Dreadsteed chain",
      doneWhen = { questTurnedIn = 7627 }, -- [C] Wheel of the Black March
      gates = { class = WARLOCK },
      sources = { drop("Mining in Blackrock Depths and Molten Core, or the Auction House") },
    },
    {
      id = "class-warlock-dreadsteed-large-brilliant-shard",
      kind = "item",
      item = 14344, -- [C] Large Brilliant Shard
      itemName = "Large Brilliant Shard",
      quantity = 6,
      purpose = "Wheel of the Black March, Dreadsteed chain",
      doneWhen = { questTurnedIn = 7627 }, -- [C] Wheel of the Black March
      gates = { class = WARLOCK },
      sources = { drop("Disenchanting level 51-60 rares, or the Auction House") },
    },
    {
      id = "class-warlock-dreadsteed-black-dragonscale",
      kind = "item",
      item = 15416, -- [C] Black Dragonscale
      itemName = "Black Dragonscale",
      -- [C] warcraft.wiki.gg quest page says 3; Icy Veins and lfcarry say 35.
      quantity = 3,
      purpose = "Doomsday Candle, Dreadsteed chain",
      doneWhen = { questTurnedIn = 7628 }, -- [C] Doomsday Candle
      gates = { class = WARLOCK },
      sources = { drop("Skinning black dragonkin (Burning Steppes, Blackrock Spire), or the Auction House") },
    },
    {
      id = "class-warlock-dreadsteed-arcanite-bar",
      kind = "item",
      item = 12360, -- [C] Arcanite Bar
      itemName = "Arcanite Bar",
      -- [C] warcraft.wiki.gg quest page says 1; Icy Veins and lfcarry say 3.
      quantity = 1,
      purpose = "Arcanite, Dreadsteed chain",
      doneWhen = { questTurnedIn = 7630 }, -- [C] Arcanite
      gates = { class = WARLOCK },
      sources = { drop("Alchemy transmute, or the Auction House") },
    },
    {
      id = "class-warlock-dreadsteed-spell",
      kind = "training",
      trainingName = "Summon Dreadsteed",
      doneWhen = { spellKnown = 23161 }, -- [C]
      purpose = "Dreadsteed of Xoroth ritual in Dire Maul West",
      gates = { class = WARLOCK, minLevel = 60 },
      sources = {
        questgiver("Burning Steppes", "Neutral", "Mor'zul Bloodbringer", 12.6, 31.6),
      },
    },
  },
}

---------------------------------------------------------------------------
-- Paladin (both factions in Forever: Horde paladins are Forsaken)
---------------------------------------------------------------------------

local PALADIN = "PALADIN"

goals[#goals + 1] = {
  id = "class-paladin-redemption",
  name = "Redemption",
  group = "Class",
  suggestWhen = { class = PALADIN },
  requirements = {
    {
      id = "class-paladin-redemption-spell",
      kind = "training",
      trainingName = "Redemption",
      doneWhen = { spellKnown = 7328 }, -- [C]
      purpose = "Level 12 paladin quest (The Tome of Divinity [F] 1641 / A Lesson in Divinity [F] 94427)",
      gates = { class = PALADIN, minLevel = 12 },
      sources = {
        questgiver("Stormwind City", "Alliance", "Duthorian Rall"),
        -- [F] Horde chain runs around Tirisfal Glades; giver not confirmed.
        questgiver("Tirisfal Glades", "Horde", "Danitha Morr", 22.1, 44.7),
      },
    },
  },
}

goals[#goals + 1] = {
  id = "class-paladin-warhorse",
  name = "Warhorse",
  group = "Class",
  suggestWhen = { class = PALADIN },
  requirements = {
    {
      id = "class-paladin-warhorse-spell",
      kind = "training",
      trainingName = "Summon Warhorse",
      doneWhen = { spellKnown = 13819 }, -- [C]
      purpose = "Level 40 paladin quest (The Tome of Nobility [F] 1661 / A Paladin's Steed [F] 94971), also teaches Apprentice Riding",
      gates = { class = PALADIN, minLevel = 40 },
      sources = {
        questgiver("Stormwind City", "Alliance", "Duthorian Rall"),
        -- [F] warcraft.wiki.gg: A Paladin's Steed, Danitha Morr (Bandarion Keep,
        -- 22.1, 44.7 on the Danitha Morr page, Wowhead npc 246378).
        questgiver("Tirisfal Glades", "Horde", "Danitha Morr", 22.1, 44.7),
      },
    },
  },
}

-- Charger: the Alliance chain (Classic quest ids) and the Forsaken chain
-- (Forever quest ids) take the same materials, so each item has one
-- Requirement per faction with that faction's turn-in quest.
-- Forsaken chain [F]: Destructoid's Forever guide (materials, givers) and
-- forever.warcraftdb.com quest titles: 97179 Collection of Goods (Ott,
-- Tarren Mill), 97182 An Offering of Vengeance (the 20 biscuits, horse feed
-- from Nathanos Blightcaller), 97184 The Divination Scryer, 97185 Justice and
-- Retribution. Which quest takes which item is [C], read from Destructoid.
local ALLIANCE_PALADIN = { class = PALADIN, faction = "Alliance" }
local HORDE_PALADIN = { class = PALADIN, faction = "Horde" }

goals[#goals + 1] = {
  id = "class-paladin-charger",
  name = "Charger",
  group = "Class",
  suggestWhen = { class = PALADIN },
  requirements = {
    {
      id = "class-paladin-charger-pickup-alliance",
      kind = "quest",
      quest = 7638, -- [F] Lord Grayson Shadowbreaker
      questName = "Lord Grayson Shadowbreaker",
      purpose = "Starts the Charger chain",
      gates = { class = PALADIN, faction = "Alliance", minLevel = 60 },
      sources = {
        -- [F] Destructoid's Forever guide: Cathedral of Light, about 50.6, 47.5.
        questgiver("Stormwind City", "Alliance", "Duthorian Rall", 50.6, 47.5),
      },
    },
    {
      id = "class-paladin-charger-pickup-horde",
      kind = "quest",
      quest = 97174, -- [F] A Worthy Endeavor
      questName = "A Worthy Endeavor",
      purpose = "Starts the Forsaken Charger chain",
      gates = { class = PALADIN, faction = "Horde", minLevel = 60 },
      sources = {
        -- [F] Destructoid: Undercity paladin trainers (Alodan the Hopeful,
        -- Breton Samuels, Garen Largo) send you to Danitha Morr.
        questgiver("Undercity", "Horde", "Alodan the Hopeful"),
      },
    },
    {
      id = "class-paladin-charger-runecloth",
      kind = "item",
      item = 14047, -- [C] Runecloth
      itemName = "Runecloth",
      quantity = 40,
      purpose = "Collection of Goods (Grimand Elmore), Charger chain",
      doneWhen = { questTurnedIn = 7642 }, -- [C] Collection of Goods
      gates = ALLIANCE_PALADIN,
      sources = { drop("Humanoids level 50+, or the Auction House") },
    },
    {
      id = "class-paladin-charger-arcanite-bar",
      kind = "item",
      item = 12360, -- [C] Arcanite Bar
      itemName = "Arcanite Bar",
      quantity = 6,
      purpose = "Collection of Goods (Grimand Elmore), Charger chain",
      doneWhen = { questTurnedIn = 7642 }, -- [C] Collection of Goods
      gates = ALLIANCE_PALADIN,
      sources = { drop("Alchemy transmute, or the Auction House") },
    },
    {
      id = "class-paladin-charger-arthas-tears",
      kind = "item",
      item = 8836, -- [C] Arthas' Tears
      itemName = "Arthas' Tears",
      quantity = 10,
      purpose = "Collection of Goods (Grimand Elmore), Charger chain",
      doneWhen = { questTurnedIn = 7642 }, -- [C] Collection of Goods
      gates = ALLIANCE_PALADIN,
      sources = { drop("Herbalism in the Plaguelands and Felwood, or the Auction House") },
    },
    {
      id = "class-paladin-charger-holy-water",
      kind = "item",
      item = 13180, -- [C] Stratholme Holy Water
      itemName = "Stratholme Holy Water",
      quantity = 5,
      purpose = "Collection of Goods (Grimand Elmore), Charger chain",
      doneWhen = { questTurnedIn = 7642 }, -- [C] Collection of Goods
      gates = ALLIANCE_PALADIN,
      sources = { drop("Supply crates in Stratholme") },
    },
    {
      id = "class-paladin-charger-manna-biscuit",
      kind = "item",
      item = 13724, -- [C] Enriched Manna Biscuit
      itemName = "Enriched Manna Biscuit",
      quantity = 20,
      purpose = "Manna-Enriched Horse Feed (Merideth Carlson, Southshore), Charger chain",
      doneWhen = { questTurnedIn = 7645 }, -- [C] Manna-Enriched Horse Feed
      gates = ALLIANCE_PALADIN,
      sources = {
        -- [C] Argent Dawn quartermaster, Friendly reputation.
        { type = "vendor", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Quartermaster Miranda Breechlock" },
      },
    },
    {
      id = "class-paladin-charger-azerothian-diamond",
      kind = "item",
      item = 12800, -- [C] Azerothian Diamond
      itemName = "Azerothian Diamond",
      quantity = 1,
      purpose = "The Divination Scryer, Charger chain",
      doneWhen = { questTurnedIn = 7646 }, -- [C] The Divination Scryer
      gates = ALLIANCE_PALADIN,
      sources = { drop("Mining thorium veins, or the Auction House") },
    },
    {
      id = "class-paladin-charger-pristine-black-diamond",
      kind = "item",
      item = 18335, -- [C] Pristine Black Diamond
      itemName = "Pristine Black Diamond",
      quantity = 1,
      purpose = "The Divination Scryer, Charger chain",
      doneWhen = { questTurnedIn = 7646 }, -- [C] The Divination Scryer
      gates = ALLIANCE_PALADIN,
      sources = { drop("High-level elites, or the Auction House") },
    },
    {
      id = "class-paladin-charger-runecloth-horde",
      kind = "item",
      item = 14047, -- [C] Runecloth
      itemName = "Runecloth",
      quantity = 40,
      purpose = "Collection of Goods (Ott, Tarren Mill), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97179 }, -- [F] Collection of Goods
      gates = HORDE_PALADIN,
      sources = { drop("Humanoids level 50+, or the Auction House") },
    },
    {
      id = "class-paladin-charger-arcanite-bar-horde",
      kind = "item",
      item = 12360, -- [C] Arcanite Bar
      itemName = "Arcanite Bar",
      quantity = 6,
      purpose = "Collection of Goods (Ott, Tarren Mill), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97179 }, -- [F] Collection of Goods
      gates = HORDE_PALADIN,
      sources = { drop("Alchemy transmute, or the Auction House") },
    },
    {
      id = "class-paladin-charger-arthas-tears-horde",
      kind = "item",
      item = 8836, -- [C] Arthas' Tears
      itemName = "Arthas' Tears",
      quantity = 10,
      purpose = "Collection of Goods (Ott, Tarren Mill), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97179 }, -- [F] Collection of Goods
      gates = HORDE_PALADIN,
      sources = { drop("Herbalism in the Plaguelands and Felwood, or the Auction House") },
    },
    {
      id = "class-paladin-charger-holy-water-horde",
      kind = "item",
      item = 13180, -- [C] Stratholme Holy Water
      itemName = "Stratholme Holy Water",
      quantity = 5,
      purpose = "Collection of Goods (Ott, Tarren Mill), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97179 }, -- [F] Collection of Goods
      gates = HORDE_PALADIN,
      sources = { drop("Supply crates in Stratholme") },
    },
    {
      id = "class-paladin-charger-manna-biscuit-horde",
      kind = "item",
      item = 13724, -- [C] Enriched Manna Biscuit
      itemName = "Enriched Manna Biscuit",
      quantity = 20,
      purpose = "An Offering of Vengeance (horse feed from Nathanos Blightcaller), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97182 }, -- [F] An Offering of Vengeance
      gates = HORDE_PALADIN,
      sources = {
        -- [C] Argent Dawn quartermaster, Friendly reputation.
        { type = "vendor", zone = "Eastern Plaguelands", faction = "Neutral", npc = "Quartermaster Miranda Breechlock" },
      },
    },
    {
      id = "class-paladin-charger-azerothian-diamond-horde",
      kind = "item",
      item = 12800, -- [C] Azerothian Diamond
      itemName = "Azerothian Diamond",
      quantity = 1,
      purpose = "The Divination Scryer (Danitha Morr), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97184 }, -- [F] The Divination Scryer
      gates = HORDE_PALADIN,
      sources = { drop("Mining thorium veins, or the Auction House") },
    },
    {
      id = "class-paladin-charger-pristine-black-diamond-horde",
      kind = "item",
      item = 18335, -- [C] Pristine Black Diamond
      itemName = "Pristine Black Diamond",
      quantity = 1,
      purpose = "The Divination Scryer (Danitha Morr), Forsaken Charger chain",
      doneWhen = { questTurnedIn = 97184 }, -- [F] The Divination Scryer
      gates = HORDE_PALADIN,
      sources = { drop("High-level elites, or the Auction House") },
    },
    {
      id = "class-paladin-charger-spell",
      kind = "training",
      trainingName = "Summon Charger",
      doneWhen = { spellKnown = 23214 }, -- [C] Alliance Charger only
      purpose = "Judgment and Redemption, the Scholomance trial",
      gates = ALLIANCE_PALADIN,
      sources = {
        questgiver("Stormwind City", "Alliance", "Lord Grayson Shadowbreaker"),
      },
    },
  },
}

---------------------------------------------------------------------------
-- Warrior
---------------------------------------------------------------------------

local WARRIOR = "WARRIOR"

goals[#goals + 1] = {
  id = "class-warrior-defensive-stance",
  name = "Defensive Stance",
  group = "Class",
  suggestWhen = { class = WARRIOR },
  requirements = {
    {
      id = "class-warrior-defensive-stance-spell",
      kind = "training",
      trainingName = "Defensive Stance",
      doneWhen = { spellKnown = 71 }, -- [C]
      purpose = "Level 10 warrior quest (also Taunt and Sunder Armor; quest ids [F] 1638, 1684, 94003, 1505, 1818 by race)",
      gates = { class = WARRIOR, minLevel = 10 },
      sources = {
        questgiver("Stormwind City", "Alliance", "Harry Burlguard"),
        questgiver("Darnassus", "Alliance", "Elanaria"),
        questgiver("The Barrens", "Horde", "Veteran Uzzek"),
        questgiver("Tirisfal Glades", "Horde", "Deathguard Dillinger"),
      },
    },
  },
}

goals[#goals + 1] = {
  id = "class-warrior-berserker-stance",
  name = "Berserker Stance",
  group = "Class",
  suggestWhen = { class = WARRIOR },
  requirements = {
    {
      id = "class-warrior-berserker-stance-pickup",
      kind = "quest",
      quest = 1718, -- [F] The Islander
      questName = "The Islander",
      purpose = "Leads to Berserker Stance",
      gates = { class = WARRIOR, minLevel = 30 },
      sources = {
        questgiver("The Barrens", "Neutral", "Klannoc Macleod"), -- Fray Island
      },
    },
    {
      id = "class-warrior-berserker-stance-spell",
      kind = "training",
      trainingName = "Berserker Stance",
      doneWhen = { spellKnown = 2458 }, -- [C]
      purpose = "Reward of The Islander chain",
      gates = { class = WARRIOR, minLevel = 30 },
      sources = {
        questgiver("The Barrens", "Neutral", "Klannoc Macleod"),
      },
    },
  },
}

---------------------------------------------------------------------------
-- Druid
---------------------------------------------------------------------------

local DRUID = "DRUID"

local druidCityGivers = {
  questgiver("Darnassus", "Alliance", "Mathrengyl Bearwalker"),
  questgiver("Thunder Bluff", "Horde", "Turak Runetotem"),
}

goals[#goals + 1] = {
  id = "class-druid-bear-form",
  name = "Bear Form",
  group = "Class",
  suggestWhen = { class = DRUID },
  requirements = {
    {
      id = "class-druid-bear-form-spell",
      kind = "training",
      trainingName = "Bear Form",
      doneWhen = { spellKnown = 5487 }, -- [C]
      purpose = "Level 10 druid quest Heeding the Call ([F] 5923 / 5926 / 94006 by race)",
      gates = { class = DRUID, minLevel = 10 },
      sources = druidCityGivers,
    },
  },
}

goals[#goals + 1] = {
  id = "class-druid-aquatic-form",
  name = "Aquatic Form",
  group = "Class",
  suggestWhen = { class = DRUID },
  requirements = {
    {
      id = "class-druid-aquatic-form-spell",
      kind = "training",
      trainingName = "Aquatic Form",
      doneWhen = { spellKnown = 1066 }, -- [C]
      purpose = "Level 16 druid quest Aquatic Form ([F] 5061 Alliance / 31 Horde)",
      gates = { class = DRUID, minLevel = 16 },
      sources = druidCityGivers,
    },
  },
}

goals[#goals + 1] = {
  id = "class-druid-cat-form",
  name = "Cat Form",
  group = "Class",
  suggestWhen = { class = DRUID },
  requirements = {
    {
      id = "class-druid-cat-form-spell",
      kind = "training",
      trainingName = "Cat Form",
      doneWhen = { spellKnown = 768 }, -- [C]
      -- [F] New in Forever: a level 20 quest, The Great Cat Spirit (98393 /
      -- 98340 / 98341 by race). Givers unknown; the city druid hubs are a guess.
      purpose = "Level 20 druid quest The Great Cat Spirit",
      gates = { class = DRUID, minLevel = 20 },
      sources = druidCityGivers,
    },
  },
}

---------------------------------------------------------------------------
-- Rogue
---------------------------------------------------------------------------

local ROGUE = "ROGUE"

goals[#goals + 1] = {
  id = "class-rogue-poisons",
  name = "Poisons",
  group = "Class",
  suggestWhen = { class = ROGUE },
  requirements = {
    {
      id = "class-rogue-poisons-skill",
      kind = "training",
      trainingName = "Poisons",
      doneWhen = { skill = "Poisons" },
      purpose = "Level 20 rogue quest (Mathias and the Defias [F] 2360 / The Shattered Salute [F] 2460)",
      gates = { class = ROGUE, minLevel = 20 },
      sources = {
        questgiver("Stormwind City", "Alliance", "Master Mathias Shaw"),
        questgiver("Orgrimmar", "Horde", "Shenthul"),
      },
    },
  },
}

---------------------------------------------------------------------------
-- Hunter
---------------------------------------------------------------------------

local HUNTER = "HUNTER"

goals[#goals + 1] = {
  id = "class-hunter-tame-beast",
  name = "Tame Beast",
  group = "Class",
  suggestWhen = { class = HUNTER },
  requirements = {
    {
      id = "class-hunter-tame-beast-spell",
      kind = "training",
      trainingName = "Tame Beast",
      doneWhen = { spellKnown = 1515 }, -- [C]
      -- Human (94792 [F]) and Skyborne (94978 [F]) givers unknown.
      purpose = "Level 10 hunter quest Taming the Beast",
      gates = { class = HUNTER, minLevel = 10 },
      sources = {
        questgiver("Dun Morogh", "Alliance", "Grif Wildheart"),
        questgiver("Teldrassil", "Alliance", "Dazalar"),
        questgiver("Durotar", "Horde", "Thotar"),
        questgiver("Mulgore", "Horde", "Yaw Sharpmane"),
      },
    },
  },
}

---------------------------------------------------------------------------
-- Priest racial spells (race-gated; issue #36)
---------------------------------------------------------------------------

-- [F] In Forever every priest racial spell comes from a quest, one at level
-- 10 and one at level 20 (warcraft.wiki.gg Priest abilities (Forever);
-- Blizzard Watch's Forever priest racials list). Spell ids are [F] from
-- Warcraft Tavern's Forever racial abilities page. Fear Ward and Devouring
-- Plague are no longer racial.
-- The quests come in one version per capital (warcraft.wiki.gg lists e.g.
-- Desperate Prayer in Stormwind, Ironforge, Darnassus, Goldshire, Kharanos,
-- Dolanaar), so the Sources are the priest trainers of each faction's
-- capitals, without NPC names. Quest ids and givers are unknown.
-- Race tokens are UnitRace's second return: [C], check in game.

local PRIEST = "PRIEST"

local allianceCapitals = {
  questgiver("Stormwind City", "Alliance", "a priest trainer"),
  questgiver("Ironforge", "Alliance", "a priest trainer"),
  questgiver("Darnassus", "Alliance", "a priest trainer"),
}

local hordeCapitals = {
  questgiver("Orgrimmar", "Horde", "a priest trainer"),
  questgiver("Undercity", "Horde", "a priest trainer"),
  questgiver("Thunder Bluff", "Horde", "a priest trainer"),
}

local function priestRacials(race, raceName, capitals, ten, twenty)
  local reqs = {}
  for _, spell in ipairs({ ten, twenty }) do
    reqs[#reqs + 1] = {
      id = "class-priest-" .. spell.key .. "-spell",
      kind = "training",
      trainingName = spell.name,
      doneWhen = { spellKnown = spell.id }, -- [F] Warcraft Tavern
      purpose = "Level " .. spell.level .. " " .. raceName .. " priest quest " .. spell.quest,
      gates = { class = PRIEST, race = race, minLevel = spell.level },
      sources = capitals,
    }
  end
  goals[#goals + 1] = {
    id = "class-priest-racials-" .. string.lower(race),
    name = raceName .. " priest spells",
    group = "Class",
    suggestWhen = { class = PRIEST, race = race },
    requirements = reqs,
  }
end

priestRacials("Human", "Human", allianceCapitals,
  { key = "divine-grace", name = "Divine Grace", id = 1277370, level = 10, quest = "Divine Grace" },
  { key = "feedback", name = "Feedback", id = 13896, level = 20, quest = "Arcane Feedback" })
priestRacials("Dwarf", "Dwarf", allianceCapitals,
  { key = "desperate-prayer", name = "Desperate Prayer", id = 13908, level = 10, quest = "Desperate Prayer" },
  -- Chastise's quest isn't listed on warcraft.wiki.gg; level 20 from Blizzard Watch.
  { key = "chastise", name = "Chastise", id = 1277331, level = 20, quest = "Chastise" })
priestRacials("NightElf", "Night Elf", allianceCapitals,
  { key = "starshards", name = "Starshards", id = 10797, level = 10, quest = "Returning Home" },
  { key = "elunes-grace", name = "Elune's Grace", id = 2651, level = 20, quest = "Elune's Grace" })
priestRacials("Gnome", "Gnome", allianceCapitals,
  { key = "confounding-flash", name = "Confounding Flash", id = 1277455, level = 10, quest = "Confounding Flash" },
  { key = "contingency-plan", name = "Contingency Plan", id = 1277462, level = 20, quest = "Contingency Plan" })
priestRacials("Troll", "Troll", hordeCapitals,
  { key = "hex-of-weakness", name = "Hex of Weakness", id = 9035, level = 10, quest = "Hex of Weakness" },
  { key = "shadowguard", name = "Shadowguard", id = 18137, level = 20, quest = "Shadowguard" })
priestRacials("Scourge", "Undead", hordeCapitals,
  { key = "touch-of-weakness", name = "Touch of Weakness", id = 2652, level = 10, quest = "Touch of Weakness" },
  { key = "dark-sacrifice", name = "Dark Sacrifice", id = 1277324, level = 20, quest = "Dark Sacrifice" })

---------------------------------------------------------------------------
-- Shaman totems (race-gated; issue #36)
---------------------------------------------------------------------------

-- Each totem Goal has one Requirement per race group, gated by race and
-- Done by the totem spell the quest teaches, so every Requirement turns
-- Done together once the spell is learned. The totems themselves are quest
-- rewards (Earth 5175, Fire 5176, Water 5177, Air 5178 [F]), not bought.
-- Dwarf chain [F]: Warcraft Tavern's Forever Dwarf shaman totem guide (NPCs,
-- coordinates, quest ids 94373 / 94449 / 94789, spell ids). Horde chains
-- [F]: Icy Veins' Forever shaman class quests (NPCs, a few path coordinates),
-- no quest ids. Skyborne: the race token "Skyborne" and the zone name
-- "Zephyr's Isle" are guesses; Icy Veins lists Horde (Windshaper) Skyborne
-- shamans only.

local SHAMAN = "SHAMAN"

local function totemReq(key, spell, spellName, level, race, quest, sources)
  return {
    id = "class-shaman-" .. key,
    kind = "training",
    trainingName = spellName,
    doneWhen = { spellKnown = spell }, -- [F] Warcraft Tavern
    purpose = "Level " .. level .. " shaman quest " .. quest,
    gates = { class = SHAMAN, race = race, minLevel = level },
    sources = sources,
  }
end

goals[#goals + 1] = {
  id = "class-shaman-earth-totem",
  name = "Earth Totem",
  group = "Class",
  suggestWhen = { class = SHAMAN },
  requirements = {
    totemReq("earth-dwarf", 8071, "Stoneskin Totem", 4, "Dwarf", "Call of Earth", {
      questgiver("Dun Morogh", "Alliance", "Teo Hammerstorm", 28.8, 66.2), -- [F] Anvilmar
    }),
    totemReq("earth-durotar", 8071, "Stoneskin Totem", 4, { "Orc", "Troll" }, "Call of Earth", {
      questgiver("Durotar", "Horde", "Canaga Earthcaller"), -- [F] Valley of Trials
    }),
    totemReq("earth-tauren", 8071, "Stoneskin Totem", 4, "Tauren", "Call of Earth", {
      questgiver("Mulgore", "Horde", "Seer Ravenfeather"), -- [F] Camp Narache
    }),
    totemReq("earth-skyborne", 8071, "Stoneskin Totem", 3, "Skyborne", "Call of Earth", {
      questgiver("Zephyr's Isle", "Horde", "Windshaper Boro"), -- [F] Thendal Grove
    }),
  },
}

goals[#goals + 1] = {
  id = "class-shaman-fire-totem",
  name = "Fire Totem",
  group = "Class",
  suggestWhen = { class = SHAMAN },
  requirements = {
    totemReq("fire-dwarf", 3599, "Searing Totem", 10, "Dwarf", "Call of Fire (94449, from any shaman trainer)", {
      questgiver("Dun Morogh", "Alliance", "Bruegs Kindleborn"), -- [F] path from 86.7, 47.0
      questgiver("Loch Modan", "Alliance", "Braldir Ashmantle", 32.0, 66.3), -- [F]
    }),
    totemReq("fire-horde", 3599, "Searing Totem", 10, { "Orc", "Troll", "Tauren" }, "Call of Fire (from any shaman trainer)", {
      questgiver("The Barrens", "Horde", "Kranal Fiss"), -- [F]
      questgiver("Durotar", "Horde", "Telf Joolan"), -- [F] path from 36, 56
    }),
    totemReq("fire-skyborne", 3599, "Searing Totem", 10, "Skyborne", "Call of Fire", {
      questgiver("Zephyr's Isle", "Horde", "Aarnor Galestrike"), -- [F] Shen'dar Village
    }),
  },
}

goals[#goals + 1] = {
  id = "class-shaman-water-totem",
  name = "Water Totem",
  group = "Class",
  suggestWhen = { class = SHAMAN },
  requirements = {
    totemReq("water-dwarf", 5394, "Healing Stream Totem", 20, "Dwarf", "Call of Water (from any shaman trainer)", {
      questgiver("Loch Modan", "Alliance", "Norric Lochthane", 41.9, 19.0), -- [F]
    }),
    totemReq("water-horde", 5394, "Healing Stream Totem", 20, { "Orc", "Troll", "Tauren", "Skyborne" }, "Call of Water (from any shaman trainer)", {
      questgiver("The Barrens", "Horde", "Brine"), -- [F] Icy Veins: near Ratchet
    }),
  },
}

-- Air Totem teaches no spell, so its Done condition is the quest pickup.
-- Only the Dwarf quest id is known; the Horde pickup (Prate Cloudseer,
-- Thousand Needles [F]) needs its Forever quest id.
goals[#goals + 1] = {
  id = "class-shaman-air-totem",
  name = "Air Totem",
  group = "Class",
  suggestWhen = { class = SHAMAN, race = "Dwarf" },
  requirements = {
    {
      id = "class-shaman-air-dwarf-pickup",
      kind = "quest",
      quest = 94789, -- [F] Call of Air
      questName = "Call of Air",
      purpose = "Level 30 shaman quest for the Air Totem (from any shaman trainer)",
      gates = { class = SHAMAN, race = "Dwarf", minLevel = 30 },
      sources = {
        -- [F] in game named Veyric Thunderhame per Warcraft Tavern.
        questgiver("Arathi Highlands", "Alliance", "Veyric Thundervein", 59.8, 27.6),
      },
    },
  },
}

ns.Data.addSet({
  name = "Class",
  clientVersion = "UNVERIFIED-draft",
  goals = goals,
})
